import { useState, useEffect } from 'react';
import { C, MOCK, fmtNum, rarityColor, statusColor, avatarColors } from './data/mockData';
import { api } from './api';

// SVG Icons
const Icons = {
  users: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>,
  video: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><polygon points="23 7 16 12 23 17 23 7"/><rect x="1" y="5" width="15" height="14" rx="2" ry="2"/></svg>,
  location: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>,
  image: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>,
  zap: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>,
  shopping: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>,
  play: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><polygon points="5 3 19 12 5 21 5 3"/></svg>,
  grid: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>,
  circle: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="12" cy="12" r="10"/></svg>,
  settings: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>,
  diamond: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M6 3h12l4 6-10 13L2 9z"/></svg>,
  bell: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>,
  logout: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>,
  calendar: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>,
  eye: () => <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>,
  heart: () => <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" stroke="none"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>,
  building: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="4" y="2" width="16" height="20" rx="2" ry="2"/><path d="M9 22v-4h6v4"/><line x1="8" y1="6" x2="8" y2="6"/><line x1="16" y1="6" x2="16" y2="6"/><line x1="12" y1="6" x2="12" y2="6"/><line x1="8" y1="10" x2="8" y2="10"/><line x1="16" y1="10" x2="16" y2="10"/><line x1="12" y1="10" x2="12" y2="10"/><line x1="8" y1="14" x2="8" y2="14"/><line x1="16" y1="14" x2="16" y2="14"/><line x1="12" y1="14" x2="12" y2="14"/></svg>,
  plus: () => <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>,
  search: () => <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>,
  menu: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="18" x2="21" y2="18"/></svg>,
  close: () => <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>,
  check: () => <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><polyline points="20 6 9 17 4 12"/></svg>,
  mail: () => <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>,
  lock: () => <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>,
};

// Components
function Badge({ label, color }) {
  return (
    <span style={{ 
      fontSize: 10, 
      fontFamily: "'DM Mono', monospace", 
      fontWeight: 700, 
      color, 
      background: color + "22", 
      border: `1px solid ${color}44`, 
      borderRadius: 20, 
      padding: "2px 8px", 
      textTransform: "uppercase", 
      letterSpacing: 1 
    }}>
      {label}
    </span>
  );
}

function Card({ children, style = {} }) {
  return (
    <div style={{ background: C.surface, border: `1px solid ${C.border}`, borderRadius: 16, padding: 20, ...style }}>
      {children}
    </div>
  );
}

function StatCard({ label, value, sub, color = C.gold, icon }) {
  return (
    <Card style={{ display: "flex", flexDirection: "column", gap: 8, position: "relative", overflow: "hidden" }}>
      <div style={{ position: "absolute", top: -20, right: -20, width: 80, height: 80, background: color + "15", borderRadius: "50%" }} />
      <div style={{ color }}>{icon}</div>
      <div style={{ fontSize: 28, fontFamily: "'Playfair Display', serif", fontWeight: 900, color }}>{fmtNum(value)}</div>
      <div style={{ fontSize: 12, color: C.muted, fontWeight: 600 }}>{label}</div>
      {sub && <div style={{ fontSize: 10, color: color + "aa", fontFamily: "'DM Mono', monospace" }}>{sub}</div>}
    </Card>
  );
}

function MiniBar({ value, max, color = C.gold }) {
  return (
    <div style={{ background: C.surfaceHigh, borderRadius: 4, height: 6, overflow: "hidden", flex: 1 }}>
      <div style={{ width: `${Math.min(100, (value / max) * 100)}%`, height: "100%", background: color, borderRadius: 4, transition: "width 0.6s ease" }} />
    </div>
  );
}

function Avatar({ initials, color = C.gold, size = 36 }) {
  return (
    <div style={{ 
      width: size, height: size, borderRadius: "50%", 
      background: color + "33", border: `2px solid ${color}66`, 
      display: "flex", alignItems: "center", justifyContent: "center", 
      fontSize: size * 0.35, fontWeight: 700, color, 
      fontFamily: "'DM Mono', monospace", flexShrink: 0 
    }}>
      {initials}
    </div>
  );
}

function SectionTitle({ children, action }) {
  return (
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", marginBottom: 16 }}>
      <h2 style={{ fontSize: 16, fontFamily: "'Playfair Display', serif", fontWeight: 700, color: C.white }}>{children}</h2>
      {action}
    </div>
  );
}

function ActionBtn({ children, onClick, color = C.gold, outline }) {
  const [hov, setHov] = useState(false);
  return (
    <button onClick={onClick} onMouseEnter={() => setHov(true)} onMouseLeave={() => setHov(false)}
      style={{ 
        fontSize: 11, fontFamily: "'DM Mono', monospace", fontWeight: 700, letterSpacing: 1, 
        padding: "5px 12px", borderRadius: 8, cursor: "pointer", transition: "all 0.2s", 
        background: outline ? "transparent" : (hov ? color + "dd" : color + "22"), 
        color, border: `1px solid ${color}55` 
      }}>
      {children}
    </button>
  );
}

function BarChart({ data, color = C.gold }) {
  const max = Math.max(...data.map(d => d.users));
  return (
    <div style={{ display: "flex", alignItems: "flex-end", gap: 4, height: 100, paddingTop: 8 }}>
      {data.map((d, i) => (
        <div key={i} style={{ flex: 1, display: "flex", flexDirection: "column", alignItems: "center", gap: 4, height: "100%", justifyContent: "flex-end" }}>
          <div style={{ width: "100%", background: color, borderRadius: "4px 4px 0 0", height: `${(d.users / max) * 80}px`, transition: "height 0.5s ease", opacity: 0.8 }} />
          <span style={{ fontSize: 9, color: C.muted, fontFamily: "'DM Mono', monospace" }}>{d.day}</span>
        </div>
      ))}
    </div>
  );
}

// Login Page
function LoginPage({ onLogin }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const data = await api.login(email, password);
      if (data.success) {
        onLogin(data.data.user);
      } else {
        setError(data.message || 'Invalid credentials');
        setLoading(false);
      }
    } catch (err) {
      setError('Unable to connect to server');
      setLoading(false);
    }
  };

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: `linear-gradient(135deg, ${C.bg} 0%, ${C.surface} 100%)`,
      padding: 20
    }}>
      <div style={{
        width: '100%',
        maxWidth: 420,
        background: C.surface,
        borderRadius: 24,
        padding: 48,
        border: `1px solid ${C.border}`,
        boxShadow: `0 25px 80px ${C.bg}80`
      }}>
        <div style={{ textAlign: 'center', marginBottom: 40 }}>
          <div style={{
            width: 64,
            height: 64,
            borderRadius: 16,
            background: `linear-gradient(135deg, ${C.red}, ${C.gold})`,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            margin: '0 auto 20px',
            color: 'white',
            fontSize: 28
          }}>
            <Icons.building />
          </div>
          <h1 style={{ 
            fontSize: 28, 
            fontFamily: "'Playfair Display', serif", 
            fontWeight: 900,
            color: C.gold,
            marginBottom: 8
          }}>
            Incredible Karnataka
          </h1>
          <p style={{ color: C.muted, fontSize: 14 }}>Admin Control Center</p>
        </div>

        {error && (
          <div style={{
            background: C.red + '22',
            border: `1px solid ${C.red}44`,
            color: C.red,
            padding: '12px 16px',
            borderRadius: 12,
            marginBottom: 20,
            fontSize: 13,
            fontFamily: "'DM Mono', monospace"
          }}>
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: 20 }}>
          <div>
            <label style={{
              display: 'block',
              fontSize: 12,
              fontWeight: 600,
              color: C.muted,
              marginBottom: 8,
              fontFamily: "'DM Mono', monospace",
              textTransform: 'uppercase',
              letterSpacing: 1
            }}>
              Email Address
            </label>
            <div style={{ position: 'relative' }}>
              <span style={{
                position: 'absolute',
                left: 16,
                top: '50%',
                transform: 'translateY(-50%)',
                color: C.muted
              }}>
                <Icons.mail />
              </span>
              <input
                type="email"
                value={email}
                onChange={e => setEmail(e.target.value)}
                placeholder="admin@karnataka.app"
                required
                style={{
                  width: '100%',
                  padding: '16px 16px 16px 48px',
                  background: C.surfaceMid,
                  border: `2px solid ${C.border}`,
                  borderRadius: 12,
                  color: C.white,
                  fontSize: 15,
                  fontFamily: "'Plus Jakarta Sans', sans-serif",
                  outline: 'none',
                  transition: 'border-color 0.2s'
                }}
              />
            </div>
          </div>

          <div>
            <label style={{
              display: 'block',
              fontSize: 12,
              fontWeight: 600,
              color: C.muted,
              marginBottom: 8,
              fontFamily: "'DM Mono', monospace",
              textTransform: 'uppercase',
              letterSpacing: 1
            }}>
              Password
            </label>
            <div style={{ position: 'relative' }}>
              <span style={{
                position: 'absolute',
                left: 16,
                top: '50%',
                transform: 'translateY(-50%)',
                color: C.muted
              }}>
                <Icons.lock />
              </span>
              <input
                type="password"
                value={password}
                onChange={e => setPassword(e.target.value)}
                placeholder="Enter your password"
                required
                style={{
                  width: '100%',
                  padding: '16px 16px 16px 48px',
                  background: C.surfaceMid,
                  border: `2px solid ${C.border}`,
                  borderRadius: 12,
                  color: C.white,
                  fontSize: 15,
                  fontFamily: "'Plus Jakarta Sans', sans-serif",
                  outline: 'none',
                  transition: 'border-color 0.2s'
                }}
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            style={{
              width: '100%',
              padding: 18,
              background: `linear-gradient(135deg, ${C.red}, ${C.gold})`,
              border: 'none',
              borderRadius: 12,
              color: 'white',
              fontSize: 15,
              fontWeight: 700,
              fontFamily: "'DM Mono', monospace",
              cursor: loading ? 'not-allowed' : 'pointer',
              opacity: loading ? 0.7 : 1,
              transition: 'all 0.3s',
              letterSpacing: 1
            }}
          >
            {loading ? 'SIGNING IN...' : 'SIGN IN'}
          </button>
        </form>

        <p style={{
          marginTop: 24,
          textAlign: 'center',
          fontSize: 12,
          color: C.muted,
          fontFamily: "'DM Mono', monospace"
        }}>
          superadmin@karnataka.app / superadmin123
        </p>
      </div>
    </div>
  );
}

// Dashboard Page
function Dashboard({ onNav }) {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.getStats().then(data => {
      if (data.success) {
        setStats(data.data);
      }
      setLoading(false);
    }).catch(() => setLoading(false));
  }, []);

  const s = stats?.stats || {};
  
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 24 }}>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(160px, 1fr))", gap: 16 }}>
        <StatCard label="Total Users" value={s.totalUsers || 0} sub={loading ? "..." : `${s.activeUsers || 0} active`} color={C.gold} icon={<Icons.users />} />
        <StatCard label="Places" value={s.totalPlaces || 0} sub="Mapped locations" color={C.green} icon={<Icons.location />} />
        <StatCard label="Videos" value={s.totalVideos || 0} sub="Uploaded" color={C.blue} icon={<Icons.video />} />
        <StatCard label="Contributions" value={s.totalContributions || 0} sub={`${s.pendingContributions || 0} pending`} color={C.orange} icon={<Icons.image />} />
        <StatCard label="Daily Active" value={s.dailyActiveUsers || 0} sub="Last 7 days" color={C.purple} icon={<Icons.zap />} />
        <StatCard label="Events" value={s.totalEvents || 0} sub="Upcoming" color={C.red} icon={<Icons.calendar />} />
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <Card>
          <SectionTitle>Weekly Activity</SectionTitle>
          <div style={{ display: "flex", gap: 16, marginBottom: 12 }}>
            {[["Users", C.gold], ["Videos", C.blue], ["Contributions", C.orange]].map(([l, c]) => (
              <span key={l} style={{ fontSize: 11, color: c, fontFamily: "'DM Mono', monospace", display: "flex", alignItems: "center", gap: 4 }}>
                <span style={{ width: 8, height: 8, borderRadius: "50%", background: c, display: "inline-block" }} />{l}
              </span>
            ))}
          </div>
          <BarChart data={MOCK.weeklyData} color={C.gold} />
        </Card>

        <Card>
          <SectionTitle children="Live Activity" action={<Badge label="LIVE" color={C.green} />} />
          <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
            {MOCK.activityFeed.map((ev, i) => (
              <div key={i} style={{ display: "flex", gap: 10, alignItems: "flex-start" }}>
                <div style={{ width: 6, height: 6, borderRadius: "50%", background: ev.color, marginTop: 5, flexShrink: 0 }} />
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 12, color: C.white }}>{ev.msg}</div>
                  <div style={{ fontSize: 10, color: C.muted, fontFamily: "'DM Mono', monospace", marginTop: 2 }}>{ev.time}</div>
                </div>
              </div>
            ))}
          </div>
        </Card>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <Card>
          <SectionTitle children="Top Explorers" action={<ActionBtn onClick={() => onNav("users")}>View All</ActionBtn>} />
          <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
            {MOCK.users.slice(0, 6).map((u, i) => (
              <div key={u.id} style={{ display: "flex", alignItems: "center", gap: 10 }}>
                <span style={{ fontSize: 11, color: C.muted, width: 16, fontFamily: "'DM Mono', monospace" }}>#{i + 1}</span>
                <Avatar initials={u.avatar} color={avatarColors[i % avatarColors.length]} />
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 13, fontWeight: 600 }}>{u.username}</div>
                  <div style={{ fontSize: 10, color: C.muted }}>Lv {u.level} - {u.coins} coins</div>
                </div>
                <MiniBar value={u.coins} max={5000} color={avatarColors[i % avatarColors.length]} />
              </div>
            ))}
          </div>
        </Card>

        <Card>
          <SectionTitle children="Pending Review" action={<ActionBtn onClick={() => onNav("contributions")}>Review All</ActionBtn>} />
          <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
            {MOCK.contributions.filter(c => c.status === "pending" || c.status === "flagged").map(c => (
              <div key={c.id} style={{ display: "flex", gap: 10, alignItems: "center", padding: "8px 12px", background: C.surfaceMid, borderRadius: 10, border: `1px solid ${c.status === "flagged" ? C.red + "44" : C.border}` }}>
                <Badge label={c.type} color={c.type === "photo" ? C.blue : c.type === "review" ? C.orange : C.purple} />
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 12, fontWeight: 600 }}>{c.userName}</div>
                  <div style={{ fontSize: 10, color: C.muted }}>{c.placeName}</div>
                </div>
                <Badge label={c.status} color={statusColor(c.status)} />
              </div>
            ))}
          </div>
        </Card>
      </div>

      <Card>
        <SectionTitle>Achievement Adoption Rates</SectionTitle>
        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(260px, 1fr))", gap: 12 }}>
          {MOCK.achievements.map(a => (
            <div key={a.id} style={{ display: "flex", gap: 10, alignItems: "center" }}>
              <div style={{ width: 8, height: 8, borderRadius: "50%", background: rarityColor(a.rarity), flexShrink: 0 }} />
              <div style={{ flex: 1 }}>
                <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 4 }}>
                  <span style={{ fontSize: 12, fontWeight: 600 }}>{a.title}</span>
                  <span style={{ fontSize: 10, color: C.muted, fontFamily: "'DM Mono', monospace" }}>{((a.unlocked / a.total) * 100).toFixed(1)}%</span>
                </div>
                <MiniBar value={a.unlocked} max={a.total} color={rarityColor(a.rarity)} />
              </div>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}

// Users Page
function UsersPage() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [selected, setSelected] = useState(null);

  useEffect(() => {
    api.getUsers({ limit: 100 }).then(data => {
      if (data.success) {
        setUsers(data.data.users.map(u => ({
          id: u.id,
          username: u.name,
          email: u.email,
          status: u.isActive ? 'active' : 'inactive',
          role: u.role,
          joined: new Date(u.createdAt).toISOString().split('T')[0],
          district: 'Karnataka',
          level: 1,
          coins: 0,
          xp: 0,
          badges: 0,
          avatar: u.name.split(' ').map(n => n[0]).join('').toUpperCase().slice(0, 2)
        })));
      }
      setLoading(false);
    }).catch(() => setLoading(false));
  }, []);

  const filtered = users.filter(u =>
    u.username?.toLowerCase().includes(search.toLowerCase()) ||
    u.email?.toLowerCase().includes(search.toLowerCase())
  );

  const toggle = async (u, field) => {
    await api.updateUser(u.id, { isActive: field === 'active' });
    setUsers(prev => prev.map(x => x.id === u.id ? { ...x, status: field } : x));
    if (selected?.id === u.id) setSelected({ ...selected, status: field });
  };

  return (
    <div style={{ display: "flex", gap: 20, height: "100%" }}>
      <div style={{ flex: 1, display: "flex", flexDirection: "column", gap: 16 }}>
        <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
          <div style={{ flex: 1, position: 'relative' }}>
            <span style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: C.muted }}>
              <Icons.search />
            </span>
            <input 
              className="search-bar" 
              value={search} 
              onChange={e => setSearch(e.target.value)} 
              placeholder="Search users by name, email, district..." 
              style={{ paddingLeft: 44 }}
            />
          </div>
          <div style={{ display: "flex", gap: 8 }}>
            {[["All", C.muted], ["Active", C.green], ["Banned", C.red]].map(([l, c]) => (
              <ActionBtn key={l} color={c}>{l}</ActionBtn>
            ))}
          </div>
        </div>

        <Card style={{ padding: 0, overflow: "auto" }}>
          {loading ? (
            <div style={{ padding: 40, textAlign: "center", color: C.muted }}>Loading users...</div>
          ) : (
            <table style={{ width: "100%", borderCollapse: "collapse" }}>
              <thead>
                <tr>
                  {["User", "Role", "Status", "Last Login", "Joined", "Actions"].map((c, i) => (
                    <th key={i} style={{ textAlign: "left", padding: "8px 12px", color: C.muted, fontFamily: "'DM Mono', monospace", fontSize: 10, letterSpacing: 1, textTransform: "uppercase", borderBottom: `1px solid ${C.border}`, fontWeight: 700 }}>{c}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {filtered.map((u) => (
                  <tr key={u.id} style={{ borderBottom: `1px solid ${C.border}20` }}
                    onMouseEnter={e => e.currentTarget.style.background = C.surfaceMid}
                    onMouseLeave={e => e.currentTarget.style.background = "transparent"}>
                    <td style={{ padding: "10px 12px" }}>
                      <div style={{ display: "flex", gap: 10, alignItems: "center" }}>
                        <Avatar initials={u.avatar || 'U'} size={32} color={u.status === "inactive" ? C.red : C.gold} />
                        <div>
                          <div style={{ fontSize: 13, fontWeight: 600 }}>{u.username}</div>
                          <div style={{ fontSize: 10, color: C.muted }}>{u.email}</div>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: "10px 12px" }}><Badge label={u.role || 'user'} color={u.role === 'superadmin' ? C.red : C.blue} /></td>
                    <td style={{ padding: "10px 12px" }}><Badge label={u.status} color={statusColor(u.status)} /></td>
                    <td style={{ padding: "10px 12px", color: C.muted, fontSize: 12 }}>{u.lastLogin ? new Date(u.lastLogin).toLocaleDateString() : 'Never'}</td>
                    <td style={{ padding: "10px 12px", color: C.muted, fontSize: 12 }}>{u.joined}</td>
                    <td style={{ padding: "10px 12px" }}>
                      <div style={{ display: "flex", gap: 6 }}>
                        <ActionBtn onClick={() => setSelected(u)} color={C.blue}>View</ActionBtn>
                        {u.status === "active"
                          ? <ActionBtn onClick={() => toggle(u, "inactive")} color={C.red}>Ban</ActionBtn>
                          : <ActionBtn onClick={() => toggle(u, "active")} color={C.green}>Unban</ActionBtn>
                        }
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>
      </div>

      {selected && (
        <div className="detail-panel">
          <Card className="detail-card">
            <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 16 }}>
              <span style={{ fontSize: 12, color: C.muted, fontFamily: "'DM Mono', monospace" }}>USER PROFILE</span>
              <button onClick={() => setSelected(null)} style={{ color: C.muted, fontSize: 16, cursor: "pointer", background: "none", border: "none" }}><Icons.close /></button>
            </div>
            <div style={{ textAlign: "center", marginBottom: 16 }}>
              <Avatar initials={selected.avatar || 'U'} size={64} color={selected.status === "inactive" ? C.red : C.gold} />
              <div style={{ fontSize: 16, fontWeight: 700, marginTop: 10 }}>{selected.username}</div>
              <div style={{ fontSize: 12, color: C.muted }}>{selected.email}</div>
              <div style={{ marginTop: 8 }}><Badge label={selected.status} color={statusColor(selected.status)} /></div>
            </div>
            <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
              {[
                ["Role", selected.role || 'user', C.blue],
                ["District", selected.district || 'Karnataka', C.muted],
                ["Joined", selected.joined, C.muted],
              ].map(([k, v, c]) => (
                <div key={k} style={{ display: "flex", justifyContent: "space-between", padding: "6px 0", borderBottom: `1px solid ${C.border}30` }}>
                  <span style={{ fontSize: 12, color: C.muted }}>{k}</span>
                  <span style={{ fontSize: 12, fontFamily: "'DM Mono', monospace", color: c }}>{v}</span>
                </div>
              ))}
            </div>
            <div style={{ marginTop: 16, display: "flex", gap: 8, flexWrap: "wrap" }}>
              {selected.status === "active"
                ? <ActionBtn color={C.red} onClick={() => { toggle(selected, "inactive"); setSelected({ ...selected, status: "inactive" }); }}>Ban User</ActionBtn>
                : <ActionBtn color={C.green} onClick={() => { toggle(selected, "active"); setSelected({ ...selected, status: "active" }); }}>Unban User</ActionBtn>
              }
            </div>
          </Card>
        </div>
      )}
    </div>
  );
}

// Videos Page
function VideosPage() {
  const [videos, setVideos] = useState(MOCK.videos);
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState("ALL");

  const filtered = videos
    .filter(v => filter === "ALL" || v.status === filter)
    .filter(v => v.title.toLowerCase().includes(search.toLowerCase()) || v.uploader.toLowerCase().includes(search.toLowerCase()));

  const setStatus = (v, status) => setVideos(prev => prev.map(x => x.id === v.id ? { ...x, status } : x));
  const remove = (v) => setVideos(prev => prev.filter(x => x.id !== v.id));

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "flex", gap: 12 }}>
        <div style={{ flex: 1, position: 'relative' }}>
          <span style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: C.muted }}>
            <Icons.search />
          </span>
          <input className="search-bar" value={search} onChange={e => setSearch(e.target.value)} placeholder="Search videos..." style={{ paddingLeft: 44 }} />
        </div>
        {["ALL", "READY", "PROCESSING", "FLAGGED"].map(s => (
          <ActionBtn key={s} color={s === "FLAGGED" ? C.red : s === "PROCESSING" ? C.orange : s === "READY" ? C.green : C.muted} onClick={() => setFilter(s)}>
            {s}
          </ActionBtn>
        ))}
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(320px, 1fr))", gap: 16 }}>
        {filtered.map(v => (
          <Card key={v.id} style={{ padding: 0, overflow: "hidden" }}>
            <div style={{ height: 140, background: `linear-gradient(135deg, ${C.surfaceMid} 0%, ${C.surfaceHigh} 100%)`, display: "flex", alignItems: "center", justifyContent: "center", position: "relative" }}>
              <div style={{ color: C.muted }}><Icons.play /></div>
              <div style={{ position: "absolute", top: 10, right: 10 }}>
                <Badge label={v.status} color={statusColor(v.status)} />
              </div>
              <div style={{ position: "absolute", bottom: 10, left: 10, display: "flex", gap: 8 }}>
                <Badge label={v.category} color={C.blue} />
              </div>
            </div>
            <div style={{ padding: 14 }}>
              <div style={{ fontSize: 14, fontWeight: 700, marginBottom: 4, color: C.white }}>{v.title}</div>
              <div style={{ fontSize: 11, color: C.muted, marginBottom: 10 }}>by {v.uploader} - {v.createdAt}</div>
              <div style={{ display: "flex", gap: 16, marginBottom: 12 }}>
                <span style={{ fontSize: 11, color: C.muted, display: 'flex', alignItems: 'center', gap: 4 }}><span style={{ color: C.muted }}><Icons.eye /></span> {fmtNum(v.views)}</span>
                <span style={{ fontSize: 11, color: C.red, display: 'flex', alignItems: 'center', gap: 4 }}><span style={{ color: C.red }}><Icons.heart /></span> {v.likes}</span>
                <span style={{ fontSize: 10, color: C.muted, fontFamily: "'DM Mono', monospace" }}>{v.tags.split(",").slice(0, 2).join(" | ")}</span>
              </div>
              <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                {v.status === "FLAGGED" && <ActionBtn onClick={() => setStatus(v, "READY")} color={C.green}>Approve</ActionBtn>}
                {v.status !== "FLAGGED" && <ActionBtn onClick={() => setStatus(v, "FLAGGED")} color={C.red}>Flag</ActionBtn>}
                <ActionBtn onClick={() => remove(v)} color={C.red} outline>Delete</ActionBtn>
                <ActionBtn color={C.blue}>Details</ActionBtn>
              </div>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}

// Places Page
function PlacesPage() {
  const [places, setPlaces] = useState(MOCK.places);
  const [search, setSearch] = useState("");
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState({});
  const [adding, setAdding] = useState(false);

  const filtered = places.filter(p =>
    p.name.toLowerCase().includes(search.toLowerCase()) ||
    p.district.toLowerCase().includes(search.toLowerCase()) ||
    p.category.toLowerCase().includes(search.toLowerCase())
  );

  const save = () => {
    if (editing) {
      setPlaces(prev => prev.map(p => p.id === editing.id ? { ...p, ...form } : p));
    } else {
      setPlaces(prev => [...prev, { ...form, id: Date.now(), views: 0, rating: 4.0, authenticity: 80, popularity: 70 }]);
    }
    setEditing(null); setAdding(false); setForm({});
  };

  const remove = (p) => setPlaces(prev => prev.filter(x => x.id !== p.id));
  const openEdit = (p) => { setEditing(p); setForm({ name: p.name, category: p.category, district: p.district }); setAdding(false); };
  const openAdd = () => { setAdding(true); setEditing(null); setForm({}); };

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "flex", gap: 12 }}>
        <div style={{ flex: 1, position: 'relative' }}>
          <span style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: C.muted }}>
            <Icons.search />
          </span>
          <input className="search-bar" value={search} onChange={e => setSearch(e.target.value)} placeholder="Search places, districts, categories..." style={{ paddingLeft: 44 }} />
        </div>
        <ActionBtn color={C.green} onClick={openAdd}><span style={{ display: 'flex', alignItems: 'center', gap: 4 }}><Icons.plus /> Add</span></ActionBtn>
      </div>

      {(editing || adding) && (
        <Card style={{ border: `1px solid ${C.gold}44` }}>
          <div style={{ fontSize: 13, fontFamily: "'DM Mono', monospace", color: C.gold, marginBottom: 14 }}>
            {editing ? `EDITING: ${editing.name}` : "ADD NEW PLACE"}
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 12 }}>
            {[["name", "Name"], ["category", "Category"], ["district", "District"]].map(([k, l]) => (
              <div key={k}>
                <label style={{ fontSize: 10, color: C.muted, display: "block", marginBottom: 4, fontFamily: "'DM Mono', monospace", textTransform: "uppercase", letterSpacing: 1 }}>{l}</label>
                <input value={form[k] || ""} onChange={e => setForm(f => ({ ...f, [k]: e.target.value }))}
                  style={{ width: "100%", background: C.surfaceMid, border: `1px solid ${C.border}`, borderRadius: 8, padding: "8px 12px", color: C.white, fontSize: 13 }} />
              </div>
            ))}
          </div>
          <div style={{ display: "flex", gap: 8, marginTop: 14 }}>
            <ActionBtn color={C.green} onClick={save}>Save</ActionBtn>
            <ActionBtn color={C.muted} onClick={() => { setEditing(null); setAdding(false); setForm({}); }}>Cancel</ActionBtn>
          </div>
        </Card>
      )}

      <Card style={{ padding: 0, overflow: "auto" }}>
        <table style={{ width: "100%", borderCollapse: "collapse" }}>
          <thead>
            <tr>
              {["Place", "Category", "District", "Rating", "Authenticity", "Popularity", "Views", "Actions"].map((c, i) => (
                <th key={i} style={{ textAlign: "left", padding: "8px 12px", color: C.muted, fontFamily: "'DM Mono', monospace", fontSize: 10, letterSpacing: 1, textTransform: "uppercase", borderBottom: `1px solid ${C.border}`, fontWeight: 700 }}>{c}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {filtered.map(p => (
              <tr key={p.id} style={{ borderBottom: `1px solid ${C.border}20` }}
                onMouseEnter={e => e.currentTarget.style.background = C.surfaceMid}
                onMouseLeave={e => e.currentTarget.style.background = "transparent"}>
                <td style={{ padding: "10px 12px", fontWeight: 600 }}>{p.name}</td>
                <td style={{ padding: "10px 12px" }}><Badge label={p.category} color={C.blue} /></td>
                <td style={{ padding: "10px 12px", color: C.muted }}>{p.district}</td>
                <td style={{ padding: "10px 12px", color: C.gold, fontFamily: "'DM Mono', monospace" }}>{p.rating}</td>
                <td style={{ padding: "10px 12px" }}>
                  <div style={{ display: "flex", gap: 8, alignItems: "center" }}>
                    <span style={{ fontSize: 11, fontFamily: "'DM Mono', monospace", color: C.green }}>{p.authenticity}%</span>
                    <MiniBar value={p.authenticity} max={100} color={C.green} />
                  </div>
                </td>
                <td style={{ padding: "10px 12px" }}>
                  <div style={{ display: "flex", gap: 8, alignItems: "center" }}>
                    <span style={{ fontSize: 11, fontFamily: "'DM Mono', monospace", color: C.orange }}>{p.popularity}%</span>
                    <MiniBar value={p.popularity} max={100} color={C.orange} />
                  </div>
                </td>
                <td style={{ padding: "10px 12px", color: C.muted }}>{fmtNum(p.views)}</td>
                <td style={{ padding: "10px 12px" }}>
                  <div style={{ display: "flex", gap: 6 }}>
                    <ActionBtn onClick={() => openEdit(p)} color={C.blue}>Edit</ActionBtn>
                    <ActionBtn onClick={() => remove(p)} color={C.red}>Del</ActionBtn>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </Card>
    </div>
  );
}

// Contributions Page
function ContributionsPage() {
  const [contribs, setContribs] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState("ALL");

  useEffect(() => {
    api.getContributions().then(data => {
      if (data.success) {
        setContribs(data.data.contributions.map(c => ({
          id: c._id,
          type: c.type?.replace('_', ' ') || 'contribution',
          userName: c.userName || 'Unknown',
          placeName: c.placeName || c.content?.slice(0, 30) || 'General',
          status: c.status || 'pending',
          createdAt: new Date(c.createdAt).toLocaleDateString(),
        })));
      }
      setLoading(false);
    }).catch(() => setLoading(false));
  }, []);

  const filtered = contribs
    .filter(c => filter === "ALL" || c.status === filter)
    .filter(c => c.userName?.toLowerCase().includes(search.toLowerCase()) || c.placeName?.toLowerCase().includes(search.toLowerCase()));

  const setStatus = (c, status) => setContribs(prev => prev.map(x => x.id === c.id ? { ...x, status } : x));
  const remove = (c) => setContribs(prev => prev.filter(x => x.id !== c.id));

  const counts = { pending: contribs.filter(c => c.status === "pending").length, flagged: contribs.filter(c => c.status === "flagged").length };

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "flex", gap: 12 }}>
        <div style={{ flex: 1, position: 'relative' }}>
          <span style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: C.muted }}>
            <Icons.search />
          </span>
          <input className="search-bar" value={search} onChange={e => setSearch(e.target.value)} placeholder="Search by user or place..." style={{ paddingLeft: 44 }} />
        </div>
        {["ALL", "pending", "approved", "rejected", "flagged"].map(s => (
          <ActionBtn key={s} color={statusColor(s) || C.muted} onClick={() => setFilter(s)}>
            {s.toUpperCase()}{s === "pending" && counts.pending > 0 ? ` (${counts.pending})` : ""}{s === "flagged" && counts.flagged > 0 ? ` (${counts.flagged})` : ""}
          </ActionBtn>
        ))}
      </div>

      <Card style={{ padding: 0, overflow: "auto" }}>
        {loading ? (
          <div style={{ padding: 40, textAlign: "center", color: C.muted }}>Loading contributions...</div>
        ) : (
          <table style={{ width: "100%", borderCollapse: "collapse" }}>
            <thead>
              <tr>
                {["Type", "User", "Content", "Status", "Date", "Actions"].map((c, i) => (
                  <th key={i} style={{ textAlign: "left", padding: "8px 12px", color: C.muted, fontFamily: "'DM Mono', monospace", fontSize: 10, letterSpacing: 1, textTransform: "uppercase", borderBottom: `1px solid ${C.border}`, fontWeight: 700 }}>{c}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {filtered.map(c => (
                <tr key={c.id} style={{ borderBottom: `1px solid ${C.border}20` }}
                  onMouseEnter={e => e.currentTarget.style.background = C.surfaceMid}
                  onMouseLeave={e => e.currentTarget.style.background = "transparent"}>
                  <td style={{ padding: "10px 12px" }}><Badge label={c.type} color={c.type === "photo" ? C.blue : c.type === "review" ? C.orange : c.type === "video" ? C.red : C.purple} /></td>
                  <td style={{ padding: "10px 12px" }}>{c.userName}</td>
                  <td style={{ padding: "10px 12px", color: C.muted }}>{c.placeName}</td>
                  <td style={{ padding: "10px 12px" }}><Badge label={c.status} color={statusColor(c.status)} /></td>
                  <td style={{ padding: "10px 12px", color: C.muted, fontFamily: "'DM Mono', monospace", fontSize: 11 }}>{c.createdAt}</td>
                  <td style={{ padding: "10px 12px" }}>
                    <div style={{ display: "flex", gap: 6 }}>
                      {c.status !== "approved" && <ActionBtn onClick={() => setStatus(c, "approved")} color={C.green}><span style={{ display: 'flex', alignItems: 'center', gap: 4 }}><Icons.check /> Approve</span></ActionBtn>}
                      {c.status !== "rejected" && <ActionBtn onClick={() => setStatus(c, "rejected")} color={C.red}>Reject</ActionBtn>}
                      {c.status !== "flagged" && <ActionBtn onClick={() => setStatus(c, "flagged")} color={C.orange}>Flag</ActionBtn>}
                      <ActionBtn onClick={() => remove(c)} color={C.red} outline>Del</ActionBtn>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </Card>
    </div>
  );
}

// Settings Page
function SettingsPage() {
  const [settings, setSettings] = useState({
    backendUrl: "http://localhost:5000",
    mongodbUri: "mongodb://localhost:27017/incredible_karnataka",
    jwtSecret: "karnataka-super-secret-jwt-key-2026",
    maintenanceMode: false,
    videoUploadEnabled: true,
    newRegistrations: true,
    flutterApiUrl: "http://localhost:3001/api",
  });

  const toggle = (k) => setSettings(s => ({ ...s, [k]: !s[k] }));

  return (
    <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 20 }}>
      <Card>
        <SectionTitle>Backend Configuration</SectionTitle>
        <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
          {[
            ["Admin API URL", "backendUrl"],
            ["Flutter API URL", "flutterApiUrl"],
            ["MongoDB URI", "mongodbUri"],
            ["JWT Secret", "jwtSecret"],
          ].map(([label, key]) => (
            <div key={key}>
              <label style={{ fontSize: 10, color: C.muted, display: "block", marginBottom: 4, fontFamily: "'DM Mono', monospace", textTransform: "uppercase", letterSpacing: 1 }}>{label}</label>
              <input value={settings[key]} onChange={e => setSettings(s => ({ ...s, [key]: e.target.value }))}
                style={{ width: "100%", background: C.surfaceMid, border: `1px solid ${C.border}`, borderRadius: 8, padding: "8px 12px", color: key.includes("Secret") ? C.muted : C.white, fontSize: 13, fontFamily: key.includes("Url") || key.includes("URI") || key.includes("Secret") ? "'DM Mono', monospace" : "inherit" }} />
            </div>
          ))}
          <ActionBtn color={C.green}>Save Config</ActionBtn>
        </div>
      </Card>

      <div style={{ display: "flex", flexDirection: "column", gap: 20 }}>
        <Card>
          <SectionTitle>Feature Flags</SectionTitle>
          <div style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            {[
              ["Maintenance Mode", "maintenanceMode", C.red],
              ["Video Upload", "videoUploadEnabled", C.green],
              ["New Registrations", "newRegistrations", C.green],
            ].map(([label, key, color]) => (
              <div key={key} style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <div>
                  <div style={{ fontSize: 13, fontWeight: 600 }}>{label}</div>
                  <div style={{ fontSize: 11, color: C.muted }}>{settings[key] ? "Enabled" : "Disabled"}</div>
                </div>
                <div onClick={() => toggle(key)} style={{ width: 44, height: 24, borderRadius: 12, background: settings[key] ? color : C.surfaceHigh, cursor: "pointer", position: "relative", transition: "background 0.2s", border: `1px solid ${C.border}` }}>
                  <div style={{ width: 18, height: 18, borderRadius: "50%", background: C.white, position: "absolute", top: 2, left: settings[key] ? 22 : 2, transition: "left 0.2s" }} />
                </div>
              </div>
            ))}
          </div>
        </Card>

        <Card>
          <SectionTitle>API Health</SectionTitle>
          <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
            {[
              ["Admin API :5000", "online", C.green],
              ["MongoDB", "online", C.green],
              ["Flutter API :3001", "online", C.green],
            ].map(([svc, status, color]) => (
              <div key={svc} style={{ display: "flex", justifyContent: "space-between", padding: "8px 12px", background: C.surfaceMid, borderRadius: 8 }}>
                <span style={{ fontSize: 13 }}>{svc}</span>
                <Badge label={status} color={color} />
              </div>
            ))}
          </div>
        </Card>
      </div>
    </div>
  );
}

// Main App
const NAV = [
  { id: "dashboard", label: "Dashboard", icon: <Icons.grid /> },
  { id: "users", label: "Users", icon: <Icons.users /> },
  { id: "videos", label: "Videos", icon: <Icons.video /> },
  { id: "places", label: "Places", icon: <Icons.location /> },
  { id: "contributions", label: "Contributions", icon: <Icons.image /> },
  { id: "settings", label: "Settings", icon: <Icons.settings /> },
];

const PAGE_TITLES = {
  dashboard: "Command Center",
  users: "User Management",
  videos: "Video Library",
  places: "Places & Locations",
  contributions: "Community Contributions",
  settings: "System Settings",
};

export default function App() {
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [user, setUser] = useState(null);
  const [page, setPage] = useState("dashboard");
  const [collapsed, setCollapsed] = useState(false);
  const notifs = 5;

  useEffect(() => {
    const token = localStorage.getItem('adminToken');
    const storedUser = localStorage.getItem('adminUser');
    if (token && storedUser) {
      setIsLoggedIn(true);
      setUser(JSON.parse(storedUser));
    }
  }, []);

  const handleLogin = (userData) => {
    setIsLoggedIn(true);
    setUser(userData);
  };

  const handleLogout = () => {
    localStorage.removeItem('adminToken');
    localStorage.removeItem('adminUser');
    setIsLoggedIn(false);
    setUser(null);
  };

  if (!isLoggedIn) {
    return <LoginPage onLogin={handleLogin} />;
  }

  const PAGE_MAP = {
    dashboard: <Dashboard onNav={setPage} />,
    users: <UsersPage />,
    videos: <VideosPage />,
    places: <PlacesPage />,
    contributions: <ContributionsPage />,
    settings: <SettingsPage />,
  };

  return (
    <div className="app-container">
      <div className={`sidebar ${collapsed ? 'collapsed' : ''}`}>
        <div className="logo">
          <div className="logo-icon"><Icons.building /></div>
          {!collapsed && (
            <div>
              <div className="logo-text">INCREDIBLE</div>
              <div className="logo-sub">Karnataka Admin</div>
            </div>
          )}
        </div>

        <nav className="nav">
          {NAV.map(n => {
            const active = page === n.id;
            return (
              <button key={n.id} onClick={() => setPage(n.id)}
                className={`nav-item ${active ? 'active' : ''}`}>
                <span className="nav-icon">{n.icon}</span>
                {!collapsed && <span className="nav-label">{n.label}</span>}
                {active && !collapsed && <span className="nav-indicator" />}
              </button>
            );
          })}
        </nav>

        <button onClick={() => setCollapsed(c => !c)} className="collapse-btn">
          {collapsed ? <Icons.play /> : "Collapse"}
        </button>
      </div>

      <div className="main-content">
        <div className="topbar">
          <div className="topbar-title">
            <h1>{PAGE_TITLES[page]}</h1>
            <span>INCREDIBLE KARNATAKA - ADMIN PORTAL</span>
          </div>
          <div className="topbar-actions">
            <div style={{ position: "relative" }}>
              <button className="notification-btn"><Icons.bell /></button>
              {notifs > 0 && <span className="notification-badge">{notifs}</span>}
            </div>
            <div className="user-info">
              <Avatar initials={user?.name?.split(' ').map(n => n[0]).join('').toUpperCase() || 'SA'} size={28} color={C.red} />
              <div>
                <div className="user-details">{user?.name || 'Super Admin'}</div>
                <div className="user-role">{user?.role?.toUpperCase() || 'FULL ACCESS'}</div>
              </div>
            </div>
            <button onClick={handleLogout} style={{
              display: 'flex',
              alignItems: 'center',
              gap: 6,
              padding: '8px 12px',
              background: C.surfaceMid,
              border: `1px solid ${C.border}`,
              borderRadius: 8,
              color: C.muted,
              fontSize: 12,
              fontFamily: "'DM Mono', monospace",
              cursor: 'pointer'
            }}>
              <Icons.logout /> Logout
            </button>
          </div>
        </div>

        <div className="page-content">
          {PAGE_MAP[page]}
        </div>
      </div>
    </div>
  );
}
