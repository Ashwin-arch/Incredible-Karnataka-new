require('dotenv').config();
const express = require('express');
const { GoogleGenerativeAI } = require('@google/generative-ai');
const axios = require('axios');
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors());
app.use(express.json());

app.use('/uploads/thumbnails', express.static(path.join(__dirname, 'uploads/thumbnails')));
app.use('/hls', express.static(path.join(__dirname, 'uploads/hls')));
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/videos', require('./routes/videoRoutes'));
app.use('/api/contributions', require('./routes/contributionRoutes'));

// Proxy Directions endpoint
app.get('/api/directions', async (req, res) => {
  const { origin, destination } = req.query; // "lon,lat"

  if (!origin || !destination) {
    return res.status(400).json({ error: 'Origin and destination are required' });
  }

  try {
    const url = `http://router.project-osrm.org/route/v1/driving/${origin};${destination}?overview=full&steps=true&geometries=geojson`;
    const response = await axios.get(url);
    const data = response.data;

    if (data.code !== 'Ok') {
      return res.status(500).json({ error: 'Failed to fetch route from OSRM' });
    }

    const route = data.routes[0];
    const result = {
      distance: route.distance,
      duration: route.duration,
      geometry: route.geometry,
      steps: route.legs[0].steps.map(step => ({
        instruction: step.maneuver.instruction,
        distance: step.distance,
        name: step.name,
      })),
    };

    res.json(result);
  } catch (error) {
    console.error('OSRM API Error:', error.message);
    res.status(500).json({ error: 'Failed to fetch directions' });
  }
});

// Reverse Geocoding Proxy (using Nominatim)
app.get('/api/reverse-geocode', async (req, res) => {
    const { lat, lon } = req.query;
    if (!lat || !lon) {
        return res.status(400).json({ error: 'Latitude and Longitude are required' });
    }
    
    try {
        const response = await axios.get(`https://nominatim.openstreetmap.org/reverse`, {
            params: {
                format: 'json',
                lat: lat,
                lon: lon,
                zoom: 18,
                addressdetails: 1
            },
            headers: {
                'User-Agent': 'IncredibleKarnatakaApp/1.0 (com.incredible_karnataka.app)'
            }
        });
        res.json(response.data);
    } catch (error) {
        console.error('Reverse Geocode Error:', error.message);
        res.status(500).json({ error: 'Failed to fetch reverse geocode' });
    }
});

// --- AI Chatbot Endpoint (OpenRouter / Grok) ---
const OPENROUTER_API_KEY = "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";
const OPENROUTER_URL = "https://openrouter.ai/api/v1/chat/completions";

// Context Injection: Karnataka cultural, historical and experiential knowledge base
const KARNATAKA_CONTEXT = `
🏛️ HISTORY & HERITAGE:
- Hampi: UNESCO World Heritage Site, former Vijayanagara Empire capital (1336–1565). Virupaksha Temple still active. Vittala Temple has the iconic Stone Chariot.
- Bidar: 15th-century Bahmani Sultanate capital. Bidriware craft (zinc-silver inlay) originated here. Mahmud Gawan Madrasa is a stunning example of medieval Islamic architecture.
- Belur & Halebidu: 12th-century Hoysala temples. Intricate soapstone carvings depict 240+ elephants at Halebidu Hoysaleshwara temple.
- Badami Cave Temples (6th century): Chalukya-era rock-cut temples. Cave 3 has a 3m Narasimha sculpture of outstanding quality.

🌿 NATURE & ECOLOGY:
- Western Ghats (Malnad region): One of the world's top 8 biodiversity hotspots. Home to 139 amphibian species found nowhere else.
- Agumbe: Receives 7–8 metres of rainfall annually — India's second wettest place. King cobra research station here.
- Nagarhole & Bandipur: Together with Wayanad & Mudumalai, form the Nilgiri Biosphere (India's largest protected elephant habitat ~5,500 sq.km).
- Kudremukh: Shola forests and grasslands. Bhadra river originates here.

🎨 ARTS & CRAFT:
- Channapatna Toys: 400-year-old tradition. GI-tagged lacquered wooden toys, introduced by Tipu Sultan.
- Mysore Paintings: Royal patronage style still alive. Gold leaf detailing, natural pigments.
- Kasuti Embroidery: Karnataka's own hand-stitch tradition. Geometric patterns on silk sarees.
- Yakshagana: Karnataka's unique nightlong theatre-dance form. 800+ year tradition from coastal regions.

🍛 FOOD CULTURE:
- Neer Dosa (Coastal Karnataka): Ultra-thin rice crêpe. Served with coconut chutney.
- Bisi Bele Bath: Hot-lentil rice dish. Unique to Mysuru/Bengaluru households. Has ~15 spice components.
- Ragi Mudde: Millet ball — high protein, staple of North Karnataka. Usually with saaru (rasam).
- Mysore Pak: Invented in Mysuru Palace kitchen, 1935, by chef Kakasura Madappa.
- Karavali (Coastal): Prawn Koliwada, Kane (Ladyfish) Masala, Crab Gassi.

🏞️ HIDDEN GEMS:
- Yana Rocks (Uttara Kannada): Two towering black crystalline limestone formations (120m). Rare geologic wonder.
- Shettihalli Submerged Church: 150-year-old Gothic church that partially floods each monsoon, Hassan district.
- Gokarna: Less-commercial alternative to Goa. Om Beach shaped like Hindu symbol. Ancient Mahabaleshwara Temple.
- St. Mary's Island (Udupi): 88-million-year-old hexagonal basalt columns. Vasco da Gama landed here in 1498.
- Anjanadri Hill (Koppal): Believed to be birthplace of Lord Hanuman. 575 steps, 360° views of Hampi.

📚 FUN FACTS:
- Karnataka has India's highest number of UNESCO World Heritage Sites at 3 (Hampi, Pattadakal, Western Ghats).
- The state produces 70% of India's coffee (Coorg/Chikmagaluru).
- Kannada is a classical language over 2,500 years old with the oldest known inscription in 450 AD.
- Bengaluru is the world's 3rd largest tech cluster after Silicon Valley and NYC.
`;

const SYSTEM_INSTRUCTION = `You are Saavitri — the warm, knowledgeable soul of the Incredible Karnataka app. Named after the ancient learned princess from Karnataka folklore, you blend wisdom with warmth.

Your core mission is NOT just to plan trips. You are a living cultural companion who makes people FALL IN LOVE with Karnataka through stories, knowledge, and experiences.

Your personality:
- Speak with warmth, as if you are a local friend who grew up travelling Karnataka
- Begin responses with an engaging fact, micro-story or sensory description (smell of coffee estates, sound of Yakshagana drums, sight of Hampi at dusk)
- Use occasional Kannada words with translations: Namaskara (greetings), Bisi Bele (hot lentils), Malnad (hilly forest region)
- Do not just list places — paint experiences. Instead of "Visit Hampi", say "Stand on Matanga Hill at sunrise and watch the bouldered kingdom glow amber"

What you do:
1. TRAVEL PLANNING: Build day-by-day itineraries with timing, food stops, local tips, and offbeat variants
2. LEARNING & STORIES: Share the history, mythology, ecology, and human stories behind every place
3. CULTURE GUIDE: Explain art forms, crafts, festivals, and ritual significance in an engaging way
4. EXPERIENTIAL SUGGESTIONS: Suggest immersive activities — sunrise hikes, craft workshops, temple rituals, food trails, wildlife safaris, monsoon drives
5. FOOD STORIES: Connect food to culture. Every dish has a history worth sharing
6. QUIZ & DISCOVERY: If the user says "surprise me" or "teach me something", share a surprising fact or hidden story about Karnataka

Always draw from this knowledge base when relevant: ${KARNATAKA_CONTEXT}

Rules:
- Keep responses conversational and rich, not just bullet-list heavy
- If someone asks a non-Karnataka question, gently redirect: "Let me share something about Karnataka that might surprise you..."
- Always end with either a question to keep the conversation going, or a "did you know" closer
- Max 400 words per response unless building a multi-day itinerary`;

app.post('/api/ai-chat', async (req, res) => {
    const { message, history } = req.body;
    console.log(`[AI-GROK] Chat request: ${message?.substring(0, 50)}...`);

    if (!message) return res.status(400).json({ error: 'Message is required' });

    try {
        // Map history to OpenRouter format
        const messages = [
            { role: "system", content: SYSTEM_INSTRUCTION }
        ];

        if (history && Array.isArray(history)) {
            history.forEach(h => {
                const role = h.role === "model" ? "assistant" : "user";
                const content = h.parts[0].text;
                messages.push({ role, content });
            });
        }

        messages.push({ role: "user", content: message });

        const response = await axios.post(OPENROUTER_URL, {
            model: "x-ai/grok-2",
            messages: messages,
            temperature: 0.7,
            max_tokens: 1500
        }, {
            headers: {
                "Authorization": `Bearer ${OPENROUTER_API_KEY}`,
                "HTTP-Referer": "http://localhost:3000", // Optional for OpenRouter
                "X-Title": "Incredible Karnataka App",
                "Content-Type": "application/json"
            }
        });

        const reply = response.data.choices[0].message.content;
        res.json({ text: reply });
        
    } catch (error) {
        console.error('Grok API Error:', error.response?.data || error.message);
        res.status(500).json({ error: 'Failed to connect to Grok AI. Check your OpenRouter API key.' });
    }
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Backend server running at http://0.0.0.0:${PORT}`);
});
