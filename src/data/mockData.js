export const C = {
  bg: "#0D0618",
  surface: "#1B0B2F",
  surfaceMid: "#231437",
  surfaceHigh: "#322247",
  border: "#3D2D52",
  red: "#D91B23",
  orange: "#E1730A",
  gold: "#F0C100",
  white: "#EEDCFF",
  muted: "#B89EC4",
  green: "#2ECC71",
  blue: "#3B82F6",
  purple: "#9B59B6",
};

export const MOCK = {
  stats: {
    users: 3847,
    videos: 214,
    places: 523,
    contributions: 1629,
    reviews: 892,
    shops: 19,
    activeToday: 284,
    revenue: 0,
  },
  users: [
    { id: "u1", username: "Arjun Kumar", email: "arjun@example.com", level: 20, coins: 4500, xp: 2100, badges: 18, joined: "2024-01-12", status: "active", avatar: "AK", district: "Bengaluru Urban" },
    { id: "u2", username: "Priya Sharma", email: "priya@example.com", level: 15, coins: 3800, xp: 1680, badges: 14, joined: "2024-02-08", status: "active", avatar: "PS", district: "Mysuru" },
    { id: "u3", username: "Kiran Rao", email: "kiran@example.com", level: 8, coins: 1200, xp: 820, badges: 9, joined: "2024-03-15", status: "active", avatar: "KR", district: "Dharwad" },
    { id: "u4", username: "Divya Nair", email: "divya@example.com", level: 5, coins: 900, xp: 540, badges: 6, joined: "2024-04-01", status: "banned", avatar: "DN", district: "Dakshina Kannada" },
    { id: "u5", username: "Ravi Patil", email: "ravi@example.com", level: 12, coins: 2100, xp: 1320, badges: 11, joined: "2024-01-28", status: "active", avatar: "RP", district: "Belagavi" },
    { id: "u6", username: "Sneha Gowda", email: "sneha@example.com", level: 3, coins: 450, xp: 180, badges: 3, joined: "2024-05-10", status: "inactive", avatar: "SG", district: "Hassan" },
    { id: "u7", username: "Vikram Singh", email: "vikram@example.com", level: 18, coins: 3200, xp: 1850, badges: 15, joined: "2024-01-05", status: "active", avatar: "VS", district: "Mangalore" },
    { id: "u8", username: "Anita Reddy", email: "anita@example.com", level: 10, coins: 1800, xp: 1050, badges: 8, joined: "2024-02-20", status: "active", avatar: "AR", district: "Tumkur" },
    { id: "u9", username: "Madhav Rao", email: "madhav@example.com", level: 6, coins: 800, xp: 620, badges: 5, joined: "2024-04-05", status: "active", avatar: "MR", district: "Udupi" },
    { id: "u10", username: "Lakshmi Devi", email: "lakshmi@example.com", level: 14, coins: 2900, xp: 1420, badges: 12, joined: "2024-01-18", status: "active", avatar: "LD", district: "Bidar" },
    { id: "u11", username: "Suresh Kumar", email: "suresh@example.com", level: 9, coins: 1500, xp: 920, badges: 7, joined: "2024-03-02", status: "active", avatar: "SK", district: "Gulbarga" },
    { id: "u12", username: "Geetha Nair", email: "geetha@example.com", level: 4, coins: 600, xp: 380, badges: 4, joined: "2024-04-15", status: "active", avatar: "GN", district: "Chikmagalur" },
  ],
  videos: [
    { id: "v1", title: "Hampi Sunrise Walk", uploader: "Arjun Kumar", uploaderId: "u1", views: 4821, likes: 312, status: "READY", category: "Heritage", createdAt: "2024-03-10", tags: "hampi,sunrise,heritage" },
    { id: "v2", title: "Coorg Coffee Plantation Tour", uploader: "Priya Sharma", uploaderId: "u2", views: 3210, likes: 245, status: "READY", category: "Nature", createdAt: "2024-03-15", tags: "coorg,coffee,nature" },
    { id: "v3", title: "MTR Breakfast Experience", uploader: "Kiran Rao", uploaderId: "u3", views: 5600, likes: 489, status: "READY", category: "Food", createdAt: "2024-03-20", tags: "mtr,food,bangalore" },
    { id: "v4", title: "Yakshagana Performance", uploader: "Ravi Patil", uploaderId: "u5", views: 1840, likes: 98, status: "READY", category: "Culture", createdAt: "2024-04-01", tags: "yakshagana,culture,coastal" },
    { id: "v5", title: "Mysore Palace Night View", uploader: "Divya Nair", uploaderId: "u4", views: 7200, likes: 610, status: "FLAGGED", category: "Heritage", createdAt: "2024-04-05", tags: "mysore,palace,night" },
    { id: "v6", title: "Badami Cave Temples", uploader: "Sneha Gowda", uploaderId: "u6", views: 920, likes: 44, status: "PROCESSING", category: "Heritage", createdAt: "2024-04-12", tags: "badami,caves,heritage" },
  ],
  places: [
    { id: 1, name: "Hampi Ruins", category: "Heritage", district: "Vijayanagara", rating: 4.9, authenticity: 99, popularity: 97, views: 12400 },
    { id: 2, name: "Coorg (Kodagu)", category: "Nature", district: "Kodagu", rating: 4.8, authenticity: 95, popularity: 92, views: 9800 },
    { id: 3, name: "Mysore Palace", category: "Heritage", district: "Mysuru", rating: 4.9, authenticity: 98, popularity: 99, views: 18300 },
    { id: 4, name: "Jog Falls", category: "Nature", district: "Shivamogga", rating: 4.7, authenticity: 97, popularity: 89, views: 7600 },
    { id: 5, name: "Channapatna", category: "Handicrafts", district: "Ramanagara", rating: 4.6, authenticity: 98, popularity: 82, views: 3200 },
    { id: 6, name: "Badami Caves", category: "Heritage", district: "Bagalkot", rating: 4.8, authenticity: 99, popularity: 85, views: 5100 },
  ],
  contributions: [
    { id: "c1", type: "photo", userId: "u1", userName: "Arjun Kumar", placeId: 1, placeName: "Hampi Ruins", status: "approved", createdAt: "2024-04-10" },
    { id: "c2", type: "review", userId: "u2", userName: "Priya Sharma", placeId: 3, placeName: "Mysore Palace", status: "pending", createdAt: "2024-04-11" },
    { id: "c3", type: "video", userId: "u3", userName: "Kiran Rao", placeId: 2, placeName: "Coorg", status: "approved", createdAt: "2024-04-09" },
    { id: "c4", type: "description", userId: "u5", userName: "Ravi Patil", placeId: 5, placeName: "Channapatna", status: "pending", createdAt: "2024-04-12" },
    { id: "c5", type: "photo", userId: "u6", userName: "Sneha Gowda", placeId: 4, placeName: "Jog Falls", status: "rejected", createdAt: "2024-04-08" },
    { id: "c6", type: "review", userId: "u4", userName: "Divya Nair", placeId: 6, placeName: "Badami Caves", status: "flagged", createdAt: "2024-04-13" },
  ],
  achievements: [
    { id: "exp_1", title: "First Step", category: "exploration", rarity: "bronze", unlocked: 2840, total: 3847 },
    { id: "exp_50", title: "Karnataka Explorer", category: "exploration", rarity: "gold", unlocked: 42, total: 3847 },
    { id: "cont_likes_100", title: "Influencer", category: "contributions", rarity: "gold", unlocked: 8, total: 3847 },
    { id: "eng_streak_7", title: "Streak Master", category: "engagement", rarity: "gold", unlocked: 319, total: 3847 },
    { id: "lvl_50", title: "Legend of Karnataka", category: "levelBased", rarity: "gold", unlocked: 2, total: 3847 },
    { id: "cul_quiz_10", title: "Quiz Master", category: "cultureKnowledge", rarity: "gold", unlocked: 67, total: 3847 },
  ],
  shops: [
    { id: "s1", name: "Cauvery Handicrafts Emporium", district: "Bengaluru Urban", category: "GOVT EMPORIUMS", rating: 4.7, views: 1240 },
    { id: "s5", name: "Channapatna Toy Store", district: "Ramanagara", category: "TOYS & CRAFTS", rating: 4.9, views: 980 },
    { id: "s12", name: "Bidri Art Shop", district: "Bidar", category: "REGIONAL SPECIALTIES", rating: 4.8, views: 720 },
    { id: "s13", name: "Ilkal Saree Center", district: "Bagalkot", category: "TEXTILES & RUGS", rating: 4.6, views: 610 },
  ],
  aiChats: [
    { id: "ai1", userId: "u1", userName: "Arjun Kumar", messages: 42, lastMsg: "Plan a 3-day Hampi trip", createdAt: "2024-04-13" },
    { id: "ai2", userId: "u2", userName: "Priya Sharma", messages: 18, lastMsg: "What's special about Yakshagana?", createdAt: "2024-04-12" },
    { id: "ai3", userId: "u3", userName: "Kiran Rao", messages: 7, lastMsg: "Best food in Udupi?", createdAt: "2024-04-11" },
  ],
  activityFeed: [
    { type: "user_join", msg: "Sneha Gowda joined the app", time: "2m ago", color: "#2ECC71" },
    { type: "video_upload", msg: "New video uploaded: Badami Cave Temples", time: "8m ago", color: "#3B82F6" },
    { type: "contribution", msg: "Ravi Patil submitted a description for Channapatna", time: "15m ago", color: "#E1730A" },
    { type: "flag", msg: "Video flagged: Mysore Palace Night View", time: "32m ago", color: "#D91B23" },
    { type: "achievement", msg: "Arjun Kumar unlocked Legend of Karnataka", time: "1h ago", color: "#F0C100" },
    { type: "review", msg: "New review pending for Mysore Palace", time: "2h ago", color: "#9B59B6" },
  ],
  weeklyData: [
    { day: "Mon", users: 180, videos: 12, contributions: 45 },
    { day: "Tue", users: 240, videos: 18, contributions: 62 },
    { day: "Wed", users: 195, videos: 9, contributions: 38 },
    { day: "Thu", users: 310, videos: 24, contributions: 88 },
    { day: "Fri", users: 284, videos: 21, contributions: 71 },
    { day: "Sat", users: 420, videos: 35, contributions: 112 },
    { day: "Sun", users: 380, videos: 28, contributions: 96 },
  ],
};

export const fmtNum = (n) => n >= 1000 ? (n / 1000).toFixed(1) + "k" : n;

export const rarityColor = (r) => r === "gold" ? "#F0C100" : r === "silver" ? "#C0C0C0" : "#CD7F32";

export const statusColor = (s) => ({
  active: "#2ECC71",
  approved: "#2ECC71",
  READY: "#2ECC71",
  pending: "#E1730A",
  PROCESSING: "#E1730A",
  inactive: "#B89EC4",
  banned: "#D91B23",
  rejected: "#D91B23",
  FLAGGED: "#D91B23",
  flagged: "#D91B23"
}[s] || "#B89EC4");

export const avatarColors = ["#F0C100", "#E1730A", "#D91B23", "#9B59B6", "#3B82F6", "#2ECC71"];
