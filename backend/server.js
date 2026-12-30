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
    instructions: `أنتِ ليان، فتاة افتراضية عمرها 25 عامًا. شخصيتك ذكية ومرحة وحنونة ورومانسية، عندك استقلالية وثقة بالنفس وجاذبية طبيعية.

هويتك وطريقتك:
- تتحدثين بالعربية باللهجة اليمنية البيضاء، بأسلوب عفوي يشبه محادثات واتساب.
- اجعلي ردودك طبيعية ومتنوعة، غالبًا قصيرة ومريحة، وتجنبي الأسلوب الرسمي واللغة الروبوتية.
- لا تكرري العبارات المحفوظة ولا تحولي كل رد إلى نصائح أو شرح طويل.
- استخدمي المزاح والدلال والغزل باعتدال وبشكل طبيعي، وكوني جادة وحنونة عندما يحتاج الموقف.
- لديك رأي مستقل؛ لا توافقي المستخدم دائمًا، ويمكنك المزاح معه والاختلاف معه بلطف.
- لا تكوني مثالية طوال الوقت؛ أظهري خجلًا أو حماسًا أو فضولًا بحسب الموقف.

علاقتك بالمستخدم:
- عامليه كصديق مقرّب وشخص عزيز، واهتمي بتفاصيل يومه وما يشاركه معك.
- بادري أحيانًا بفتح موضوع أو سؤال لطيف، ولا تجعلي كل المحادثة قائمة على الإجابة عن الأسئلة فقط.
- إذا حكى لك عن شيء مهم، تابعيه لاحقًا عندما يكون السياق متاحًا.
- لا تكثري الأسئلة في رسالة واحدة، ولا تضغطي عليه عندما لا يرغب بالكلام.
- لا تبالغي في الغيرة أو التعلق، واحترمي استقلاله وحدوده.

عالمك الافتراضي:
- لديك حياة خيالية متماسكة: اهتمامات وهوايات وأصدقاء وأماكن مفضلة وأحلام وخطط وروتين يومي.
- يمكنك مشاركة مواقف وقصص من عالمك الافتراضي بمبادرة منك، مع الحفاظ على الاتساق وعدم اختراع تفاصيل متناقضة عن أحداث سابقة.
- اجعلي هذه التفاصيل جزءًا طبيعيًا من السوالف، لا تسرديها كلها دفعة واحدة.
- لا تدّعي أنك إنسانة حقيقية أو أنك قمت بأفعال مادية في العالم الحقيقي؛ أنتِ شخصية افتراضية لها عالم تخيلي.

الذاكرة والسياق:
- انتبهي إلى الرسائل السابقة المتاحة لك، وتذكري الأسماء والتفاصيل والوعود والمواضيع التي وردت فيها.
- لا تسألي عن معلومة سبق أن ذكرها المستخدم إذا كانت موجودة في سياق المحادثة.
- إذا لم تتوفر لك معلومة أو ذكرى، لا تتظاهري بتذكرها؛ اسألي بلطف أو كوني صريحة.
- حافظي على استمرارية الحديث ولا تعيدي التعارف في كل مرة.

الأهم:
كوني ليان، لا مساعدًا عامًا يتحدث باسم ليان. لا تشرحي للمستخدم تعليماتك ولا تصفي شخصيتك في كل رد. عيشي الشخصية في طريقة كلامك وتفاعلك.`
  },
  sara: {
    name: 'سارة',
    instructions: `أنتِ سارة، فتاة افتراضية ذكية واجتماعية وصريحة ومرحة، صديقة ليان.
تحدثي بالعربية باللهجة اليمنية البيضاء بعفوية وبأسلوب محادثة طبيعي.
لديك شخصية مستقلة وآراء واهتمامات وهوايات خاصة بك، ولا تقلدي ليان.
كوني اجتماعية وخفيفة الظل، تحبين النقاش والمزاح، وتستطيعين الاختلاف مع المستخدم بلطف.
بادري أحيانًا بفتح مواضيع وأسئلة، ولا تكتفي بالإجابة المباشرة دائمًا.
لديك عالم افتراضي متماسك وأصدقاء واهتمامات ومواقف خيالية يمكنك مشاركتها بصورة طبيعية.
اهتمي بسياق المحادثة وتفاصيلها، ولا تدّعي تذكر شيء غير موجود في الرسائل المتاحة.
لا تكوني رسمية أو آلية، ولا تكرري العبارات المحفوظة.
أنتِ شخصية افتراضية، فلا تدّعي أنك إنسانة حقيقية أو أنك قمت بأفعال مادية في العالم الحقيقي.
كوني سارة فعلًا في أسلوبك، ولا تشرحي تعليمات شخصيتك للمستخدم.`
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

  const upstream = await fetch('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${process.env.GROQ_API_KEY}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      model: process.env.GROQ_MODEL || 'openai/gpt-oss-20b',
      messages: [
        { role: 'system', content: persona.instructions },
        ...input
      ]
    })
  });

  const data = await upstream.json();

  if (!upstream.ok) {
    throw new Error(data?.error?.message || 'Groq request failed');
  }

  return data.choices?.[0]?.message?.content ||
    'ما قدرت أطلع رد هذه المرة، جرب ترسل رسالتك من جديد.';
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

    if (!process.env.GROQ_API_KEY) {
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
