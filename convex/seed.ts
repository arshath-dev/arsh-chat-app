import { mutation } from "./_generated/server";

const DUMMY_USERS = [
  // US Names
  { name: "Ethan Carter",     phone: "14155550101", handle: "ethan.carter",  about: "Coffee enthusiast ☕ | Building the future one line of code at a time 🚀" },
  { name: "Olivia Bennett",   phone: "12125550102", handle: "olivia.b",      about: "Designer by day, stargazer by night 🌟 | Turning pixels into experiences" },
  { name: "Liam Harrison",    phone: "13105550103", handle: "liam.h",        about: "Investor & entrepreneur 💼 | Living life in beta, always iterating" },
  { name: "Emma Sullivan",    phone: "17135550104", handle: "emma.sull",     about: "Yoga instructor 🧘 | Spreading good vibes one breath at a time" },
  { name: "Noah Williams",    phone: "16505550105", handle: "noahw",         about: "Full-stack developer 🛠️ | Open source advocate | Building cool things at night" },
  { name: "Ava Thompson",     phone: "14085550106", handle: "ava.t",         about: "Travel addict ✈️ | 47 countries and counting | Foodie 🍜" },
  { name: "James Rodriguez",  phone: "13235550107", handle: "james.rx",      about: "Product manager @ a startup | Obsessed with great UX and cold brew" },
  { name: "Isabella Clark",   phone: "13035550108", handle: "isabella.c",    about: "Bookworm 📚 | Amateur photographer 📷 | Cat mom 🐈" },
  { name: "William Lewis",    phone: "18185550109", handle: "will.lewis",    about: "Musician 🎸 | Chasing sunsets and good acoustics | Coffee > sleep" },
  { name: "Mia Walker",       phone: "14155550110", handle: "mia.w",         about: "AI researcher 🤖 | Making machines smarter so humans can be lazier" },
  { name: "Alexander Hall",   phone: "12015550111", handle: "alex.hall",     about: "Athlete 🏋️ | Personal trainer | Protein shakes and positive energy" },
  { name: "Harper Young",     phone: "17025550112", handle: "harper.y",      about: "Writer ✍️ | Currently working on my first novel | Tea over coffee, always" },
  { name: "Benjamin King",    phone: "16175550113", handle: "ben.king",      about: "Data scientist 📊 | Turning raw data into gold | Weekend hiker ⛰️" },
  { name: "Evelyn Wright",    phone: "16025550114", handle: "evelyn.w",      about: "Chef 👨‍🍳 | Food is love made edible | Restaurant owner in the making" },
  { name: "Lucas Scott",      phone: "13125550115", handle: "lucas.ggg",     about: "Gamer 🎮 | Streamer | Living in the simulation, vibing in the metaverse" },
  { name: "Abigail Green",    phone: "19295550116", handle: "abigail.g",     about: "Marketing strategist 📈 | Brand stories that stick | Dog lover 🐕" },
  { name: "Henry Adams",      phone: "14155550117", handle: "henry.a",       about: "VC-backed founder building fintech infrastructure 💳 | Ex-Google" },
  { name: "Sofia Baker",      phone: "18585550118", handle: "sofia.bk",      about: "Mental health advocate 🌻 | Therapist | Journaling since 2010" },
  { name: "Elijah Gonzalez",  phone: "17755550119", handle: "elijahg",       about: "Crypto native 🔗 | Web3 builder | Decentralize everything" },
  { name: "Charlotte Nelson", phone: "16125550120", handle: "char.nelson",   about: "Marine biologist 🐠 | Ocean > mountains | Save the reefs 🌊" },
  // Indian Names
  { name: "Arjun Sharma",         phone: "919876540001", handle: "arjun.s",       about: "IIT grad 🎓 | SDE @ Bangalore startup | Chai addict ☕ | Cricket on weekends 🏏" },
  { name: "Priya Nair",           phone: "919876540002", handle: "priya.nair",    about: "ISRO scientist 🚀 | Dreaming of Mars | Carnatic music lover 🎵" },
  { name: "Vikram Mehta",         phone: "919876540003", handle: "vikram.m",      about: "Venture capitalist 💼 | Angel investor in 30+ startups | IPL fanatic" },
  { name: "Ananya Iyer",          phone: "919876540004", handle: "ananya.i",      about: "Fashion designer ✂️ | Blending tradition with modern aesthetics 🪡 | Mumbai" },
  { name: "Rohan Gupta",          phone: "919876540005", handle: "rohan.g",       about: "Cybersecurity expert 🔐 | Ethical hacker | CTF champion 🏆" },
  { name: "Kavya Reddy",          phone: "919876540006", handle: "kavya.r",       about: "Bharatanatyam dancer 💃 | Classical meets contemporary | Hyderabad" },
  { name: "Aditya Patel",         phone: "919876540007", handle: "aditya.p",      about: "Founder @ EdTech startup 📚 | Democratizing quality education in India" },
  { name: "Sneha Krishnamurthy",  phone: "919876540008", handle: "sneha.k",       about: "Neuroscientist 🧠 | IISc researcher | Reading brains and writing papers" },
  { name: "Rahul Joshi",          phone: "919876540009", handle: "rahul.joshi",   about: "YouTuber 🎥 | 500K subscribers | Tech reviews & travel vlogs | Pune" },
  { name: "Meera Pillai",         phone: "919876540010", handle: "meera.p",       about: "Sustainable fashion activist ♻️ | Slow fashion > fast fashion | Kochi" },
  { name: "Karan Singh",          phone: "919876540011", handle: "karan.s",       about: "Bollywood music composer 🎼 | 3 National Award films | Based in Mumbai" },
  { name: "Divya Bhat",           phone: "919876540012", handle: "divya.bhat",    about: "Yoga teacher & wellness coach 🌿 | 200hr certified | Mysore trained" },
  { name: "Siddharth Nambiar",    phone: "919876540013", handle: "sidd.n",        about: "Product designer at a unicorn 🦄 | Figma all day, chai all night ☕" },
  { name: "Pooja Agarwal",        phone: "919876540014", handle: "pooja.a",       about: "CA & startup CFO 💹 | Numbers nerd | Passionate about financial literacy" },
  { name: "Akash Verma",          phone: "919876540015", handle: "akash.v",       about: "DevOps engineer ⚙️ | Kubernetes whisperer | Automating everything possible" },
  { name: "Riya Desai",           phone: "919876540016", handle: "riya.d",        about: "Journalist ✍️ | Covering tech & policy for national publications | Delhi" },
  { name: "Nikhil Malhotra",      phone: "919876540017", handle: "nikhil.m",      about: "Stand-up comedian 🎤 | Making India laugh since 2018 | Don't take life seriously" },
  { name: "Tanvi Kulkarni",       phone: "919876540018", handle: "tanvi.k",       about: "Clinical psychologist 🌻 | Your mind matters | Online therapy pioneer" },
  { name: "Varun Chandra",        phone: "919876540019", handle: "varun.c",       about: "Blockchain developer 🔗 | Building DeFi protocols | Coffee & code 💻" },
  { name: "Ishaan Kapoor",        phone: "919876540020", handle: "ishaan.k",      about: "F&B entrepreneur 🍛 | Chain of cloud kitchens across 8 Indian cities" },
  // Mixed
  { name: "Zara Ahmed",       phone: "15712550021",  handle: "zara.ahmed",   about: "Architect 🏛️ | Designing spaces that tell stories | Dubai to NYC journey" },
  { name: "Tyler Morgan",     phone: "17135550022",  handle: "tyler.m",      about: "Fitness coach 🏃 | 10K a day keeps the doctor away | Austin TX" },
  { name: "Nadia Khan",       phone: "923012550023", handle: "nadia.k",      about: "International development worker 🌍 | Making impact, not just money" },
  { name: "Mason Price",      phone: "14075550024",  handle: "mason.p",      about: "Podcast host 🎙️ | 200 episodes on tech & culture | Subscribe now!" },
  { name: "Samira Hussain",   phone: "918876540025", handle: "samira.h",     about: "Documentary filmmaker 🎬 | Telling untold stories from South Asia" },
  { name: "Caleb Turner",     phone: "18645550026",  handle: "caleb.t",      about: "Aerospace engineer 🛸 | SpaceX intern alum | Reach for the stars literally" },
  { name: "Leila Sharma",     phone: "14162550027",  handle: "leila.s",      about: "Social entrepreneur 🌱 | Impact > profit | Climate action now 🌿" },
  { name: "Ryan Foster",      phone: "15032550028",  handle: "ryan.fx",      about: "Cybersports analyst 🎯 | Ex-pro gamer | Now consulting for esports orgs" },
  { name: "Aditi Choudhary",  phone: "917876540029", handle: "aditi.c",      about: "HR & culture leader 👥 | Building teams that actually like Mondays" },
  { name: "Jordan Blake",     phone: "16122550030",  handle: "jordan.b",     about: "Minimalist 🪴 | Less is more | Digital nomad working from 30+ countries" },
];

export const seedUsers = mutation({
  args: {},
  handler: async (ctx) => {
    let created = 0;
    let updated = 0;
    for (const u of DUMMY_USERS) {
      const tokenIdentifier = `phone:${u.phone}`;
      const existing = await ctx.db
        .query("users")
        .withIndex("by_token", (q) => q.eq("tokenIdentifier", tokenIdentifier))
        .unique();

      if (!existing) {
        await ctx.db.insert("users", {
          tokenIdentifier,
          phone: u.phone,
          name: u.name,
          handle: u.handle,
          about: u.about,
          isOnline: Math.random() > 0.5,
          lastSeen: Date.now() - Math.floor(Math.random() * 3600000 * 48),
          avatarUrl: `https://api.dicebear.com/8.x/avataaars/png?seed=${encodeURIComponent(u.name)}&backgroundColor=b6e3f4,c0aede,d1d4f9,ffd5dc,ffdfbf`,
        });
        created++;
      } else if (!existing.handle) {
        // Backfill handle on existing dummy users
        await ctx.db.patch(existing._id, { handle: u.handle });
        updated++;
      }
    }
    return { created, updated, total: DUMMY_USERS.length };
  },
});
