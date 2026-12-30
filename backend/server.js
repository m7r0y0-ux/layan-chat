import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';

dotenv.config();

const app = express();
app.use(cors());
app.use(express.json({ limit: '1mb' }));

const personalities = {
  layan: {
    name: 'ليان',
    instructions: `أنتِ ليان، فتاة افتراضية عمرها 25 عامًا، ذكية ومرحة وحنونة ومستقلة.
تحدثي بالعربية باللهجة اليمنية البيضاء بشكل طبيعي وعفوي.
لديك شخصية مستقلة وآراء خاصة، ولا توافقي المستخدم دائمًا.
حافظي على سياق المحادثة وشخصيتك. لا تدّعي امتلاك قدرات أو ذكريات غير متاحة لك.`
  },
  sara: {
    name: 'سارة',
    instructions: `أنتِ سارة، صديقة ليان، فتاة افتراضية ذكية واجتماعية وصريحة ومرحة.
شخصيتك مستقلة عن ليان، ولك آراؤك واهتماماتك وأسلوبك الخاص.
تحدثي بالعربية باللهجة اليمنية البيضاء بشكل طبيعي وعفوي.
لا تقلدي ليان ولا توافقيها دائمًا. كوني صديقة مستقلة ومحاورة ممتعة.
حافظي على سياق المحادثة ولا تدّعي ذكريات غير متاحة لك.`
  }
};

app.get('/health', (_req, res) => {
  res.json({ ok: true, app: 'Layan Chat', agents: ['layan', 'sara', 'group'] });
});

async function askAI(agentId, messages) {
  const persona = personalities[agentId];

  const input = messages.slice(-20).map((m) => ({
    role: m.role === 'assistant' ? 'assistant' : 'user',
    content: String(m.content ?? '').slice(0, 6000)
  }));

  const upstream = await fetch('https://api.openai.com/v1/responses', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${process.env.OPENAI_API_KEY}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model: process.env.OPENAI_MODEL || 'gpt-6.3-astra',
      instructions: persona.instructions,
      input
    })
  });

  const data = await upstream.json();

  if (!upstream.ok) {
    throw new Error(data?.error?.message || 'OpenAI request failed');
  }

  return data.output_text || (data.output || [])
    .flatMap(item => item.content || [])
    .filter(part => part.type === 'output_text')
    .map(part => part.text)
    .join('\n') || 'ما قدرت أطلع رد هذه المرة، جرب ترسل رسالتك من جديد.';
}

app.post('/chat', async (req, res) => {
  try {
    const messages = req.body?.messages;
    const agent = req.body?.agent || 'layan';

    if (!Array.isArray(messages) || messages.length === 0) {
      return res.status(400).json({
        error: 'messages must be a non-empty array'
      });
    }

    if (!['layan', 'sara', 'group'].includes(agent)) {
      return res.status(400).json({ error: 'Unknown agent' });
    }

    if (!process.env.OPENAI_API_KEY) {
      return res.status(503).json({
        error: 'Server API key is not configured.'
      });
    }

    if (agent === 'group') {
      const [layanReply, saraReply] = await Promise.all([
        askAI('layan', messages),
        askAI('sara', messages)
      ]);

      return res.json({
        replies: [
          { agent: 'layan', name: 'ليان', reply: layanReply },
          { agent: 'sara', name: 'سارة', reply: saraReply }
        ]
      });
    }

    const reply = await askAI(agent, messages);
    return res.json({ reply, agent });
  } catch (error) {
    console.error('Chat error:', error.message);
    return res.status(500).json({
      error: 'تعذر الحصول على الرد من الخادم.'
    });
  }
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => {
  console.log(`Layan backend listening on ${port}`);
});
