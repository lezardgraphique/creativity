// Relais entre Creativity et l'API Mistral.
// La clé reste côté serveur : variable d'environnement Netlify MISTRAL_API_KEY.

const MISTRAL_URL = 'https://api.mistral.ai/v1/chat/completions';
const MODEL = process.env.MISTRAL_MODEL || 'mistral-small-latest';
const MAX_PROMPT = 600;

const headers = {
  'Content-Type': 'application/json',
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'Content-Type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

const reply = (status, body) =>
  new Response(JSON.stringify(body), { status, headers });

function systemPrompt(mode, width, height) {
  if (mode === 'rewrite') {
    return [
      "Tu es rédacteur pour un studio graphique. Tu réécris un texte court d'affiche ou de post.",
      "Réponds uniquement en JSON : {\"text\": \"...\"}.",
      'Garde la langue du texte, reste bref (moins de 12 mots), utilise \\n pour les retours à la ligne.',
    ].join('\n');
  }
  return [
    `Tu es directeur artistique. Tu composes un visuel de ${width} × ${height} px dans un style néon : fond très sombre, couleurs vives (rose #FF2D95, cyan #00E5FF, violet #9B5CFF), lisible et épuré.`,
    'Réponds uniquement en JSON avec ce format :',
    '{"backgroundColor":"#RRGGBB","layers":[{"type":"text|rectangle|ellipse","name":"...","x":0,"y":0,"width":100,"height":100,"color":"#RRGGBB","text":"...","fontSize":48}]}',
    `Coordonnées en pixels, chaque calque entièrement dans le cadre ${width} × ${height}. Entre 2 et 7 calques, du fond vers l'avant.`,
    "Les calques texte ont \"text\" et \"fontSize\" (entre 24 et 180) ; prévois une hauteur suffisante pour le texte. Écris les textes dans la langue de la demande.",
  ].join('\n');
}

export default async (request) => {
  if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers });
  if (request.method !== 'POST') return reply(405, { error: 'Méthode non autorisée.' });

  const key = process.env.MISTRAL_API_KEY;
  if (!key) return reply(503, { error: "L'assistant Mistral n'est pas encore configuré (clé API manquante)." });

  let input;
  try {
    input = await request.json();
  } catch {
    return reply(400, { error: 'Requête illisible.' });
  }

  const mode = input?.mode === 'rewrite' ? 'rewrite' : 'design';
  const prompt = String(input?.prompt ?? '').trim().slice(0, MAX_PROMPT);
  if (!prompt) return reply(400, { error: 'Décris ce que tu veux obtenir.' });
  const width = Math.round(Math.min(Math.max(Number(input?.width) || 1080, 100), 4000));
  const height = Math.round(Math.min(Math.max(Number(input?.height) || 1080, 100), 4000));

  let response;
  try {
    response = await fetch(MISTRAL_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${key}` },
      body: JSON.stringify({
        model: MODEL,
        temperature: 0.7,
        max_tokens: mode === 'rewrite' ? 200 : 1500,
        response_format: { type: 'json_object' },
        messages: [
          { role: 'system', content: systemPrompt(mode, width, height) },
          { role: 'user', content: prompt },
        ],
      }),
    });
  } catch {
    return reply(502, { error: 'Mistral est injoignable pour le moment.' });
  }

  if (!response.ok) {
    const status = response.status === 429 ? 429 : 502;
    return reply(status, {
      error: status === 429
        ? 'Trop de demandes à Mistral, réessaie dans un instant.'
        : `Mistral a renvoyé une erreur (${response.status}).`,
    });
  }

  try {
    const data = await response.json();
    const content = data?.choices?.[0]?.message?.content ?? '';
    return reply(200, { mode, result: JSON.parse(content) });
  } catch {
    return reply(502, { error: "La réponse de Mistral n'a pas pu être lue." });
  }
};
