"""
BharatNavX Voice API Handler
Provides intelligent Q&A for voice queries about Hyderabad tourism
"""

KNOWLEDGE_BASE = {
    # Greeting & Help
    "hi": "Namaste! 🙏 I'm your Hyderabad Tourism Assistant. Ask me about places to visit, food to try, areas to explore, or anything about Hyderabad!",
    "hello": "Hello! Welcome to BharatNavX. I can help you find tourist places, restaurants, hotels, and travel information about Hyderabad.",
    "help": "I can help you with: tourist attractions, local food, shopping areas, lakes, parks, hotels, and travel tips for Hyderabad.",
    "who are you": "I'm BharatNavX, your AI-powered Hyderabad tourism assistant. I can answer questions about places, food, culture, and travel in the City of Pearls!",
    
    # Food & Dining
    "biryani": "🍛 Hyderabad's famous Biryani! Must-try places: Paradise Restaurant, Hotel Shadab, and Shah Ghouse. Each has its own recipe and style.",
    "haleem": "🍖 Haleem is a meat and lentil dish cooked slowly. Best during Ramadan at Old City restaurants like Shadab and Karachi Bakery.",
    "irani chai": "☕ Irani Chai is sweet tea served with rusks or bun. Try it at legendary cafes like Cafe Irani or bakeries in Old City.",
    "osmania biscuit": "🍪 Osmania Biscuits are a famous Hyderabadi snack. Crispy and delicious! Available at bakeries throughout the city.",
    "food": "🍽️ Hyderabad's must-try foods: Biryani, Haleem, Gongura, Bun Maska, Irani Chai, Naan, Kebabs, and Shami Kebab.",
    "restaurant": "🏪 Popular restaurants: Paradise, Shadab, Shah Ghouse, OH Calcutta, Barbecue Company, and Karachi Bakery.",
    "eat": "Come hungry! Hyderabad has amazing food. Visit Old City for authentic cuisine, Banjara Hills for modern restaurants.",
    
    # Heritage & Monuments
    "charminar": "🏛️ Charminar is the iconic monument built in 1591. It's 56 meters tall with 4 minarets. Open 9:30 AM to 5:30 PM. Entry: ₹40 for Indians, ₹40 for foreigners.",
    "golconda": "🏰 Golconda Fort is a magnificent 13th-century fortress on a hilltop. Famous for its acoustics and Koh-i-Noor diamond history. Entry: ₹70 Indians, ₹200 foreigners.",
    "mecca masjid": "🕌 Mecca Masjid is one of India's largest mosques, built in 1694. It can accommodate 10,000 worshippers. Beautiful courtyard and architecture.",
    "salarjung": "🎨 Salarjung Museum has over 43,000 artifacts. One of India's largest museums. Entry: ₹70 Indians, ₹150 foreigners.",
    "heritage": "🏛️ Must-see heritage sites: Charminar, Golconda Fort, Qutb Shahi Tombs, Falaknuma Palace, and Birla Mandir.",
    "monument": "Historical monuments in Hyderabad tell tales of the Nizams and Mughal era. Visit Old City for the best experience!",
    
    # Lakes & Nature
    "hussain sagar": "💧 Hussain Sagar Lake is a scenic 1,860-acre artificial lake built in 1563. Central Buddha statue is 17 meters tall. Great for boating and sunset views.",
    "osman sagar": "🌊 Osman Sagar Lake spans 1,346 acres. Named after Mir Osman Ali Khan. Perfect for birdwatching, especially in winter months.",
    "lake": "💧 Hyderabad has beautiful lakes: Hussain Sagar, Osman Sagar, Himayat Sagar. Great for boating, walking, and photography.",
    "nature": "🌳 Enjoy nature at KBR Park, Mrugavani National Park, Nehru Zoological Park, and beautiful botanical gardens.",
    "park": "🌿 Parks in Hyderabad: KBR Park, Lumbini Park, Sanjeevaiah Park, Indira Park. Perfect for morning walks and picnics.",
    
    # Shopping & Bazaars
    "laad bazaar": "🛍️ Laad Bazaar is famous for bangles, jewelry, and traditional items. Located near Charminar. Colorful and vibrant!",
    "pearls": "💎 Hyderabad is known as the Pearl City! Visit Laad Bazaar for traditional jewelry and pearl items.",
    "shopping": "🛍️ Shop at Laad Bazaar for traditional items, Jubilee Hills for malls, Secunderabad for markets.",
    "market": "Hyderabad has bustling markets: Laad Bazaar, Monda Market, Begumpet Market, and modern malls.",
    "souvenir": "Get traditional souvenirs: Brass items, pearls, bangles, Nilofer biscuits, Osmania biscuits at Laad Bazaar.",
    
    # Areas & Localities
    "jubilee hills": "🏙️ Jubilee Hills is an upscale residential and commercial area with malls, restaurants, and parks.",
    "banjara hills": "🌳 Banjara Hills is a beautiful area with gardens, restaurants, and premium lifestyle.",
    "old city": "🏛️ Old City is the historical heart of Hyderabad with Charminar, bazaars, and authentic cuisine.",
    "secunderabad": "🏘️ Secunderabad is a major city area with shopping, dining, and railway station.",
    "madhapur": "💼 Madhapur is part of the IT corridor with modern infrastructure and businesses.",
    
    # Travel & Logistics
    "airport": "Rajiv Gandhi International Airport is well-connected to major Indian and international cities.",
    "how to reach": "Fly into Hyderabad Airport or travel by train to Hyderabad railway station. Local transport: Auto, bus, metro.",
    "taxi": "Local taxis and auto-rickshaws are available. Metro rail is modern and affordable.",
    "metro": "Hyderabad Metro is modern, clean, and affordable. Good connectivity to most areas.",
    "transport": "Get around by Metro, Auto, Taxi, or Bus. Autos are the most common local transport.",
    
    # Weather & Best Time
    "weather": "Hyderabad is hot and humid. Best: October to March. Monsoon: June-August. Summer: March-May (very hot).",
    "best time": "October to March is ideal! Weather is pleasant, and it's tourism season.",
    "time to visit": "Visit Hyderabad from October to February for the best weather and minimal crowds.",
    "season": "Peak season: October to March. Monsoon: June-August (green and beautiful but humid).",
}

def get_answer(question):
    """Get an intelligent answer for any question"""
    question = question.lower().strip()
    
    # Exact and keyword matching
    for keyword, answer in KNOWLEDGE_BASE.items():
        if keyword in question:
            return answer
    
    # Default helpful response
    default_responses = [
        "That's a great question! I'm still learning about Hyderabad. Try asking about Charminar, Golconda, Biryani, or local areas.",
        "I don't have specific information about that yet. But I can tell you about tourist places, food, shopping, and travel tips!",
        "Ask me about Hyderabad's famous biryani, historical monuments, beautiful lakes, or shopping areas!",
        "I can help with travel planning! Ask about hotels, food, attractions, or the best time to visit.",
    ]
    
    import random
    return random.choice(default_responses)
