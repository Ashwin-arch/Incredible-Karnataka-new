const API_BASE = 'http://localhost:5000/api';

class ApiService {
  token = localStorage.getItem('adminToken');

  async login(email, password) {
    const res = await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    });
    const data = await res.json();
    if (data.success) {
      this.token = data.data.token;
      localStorage.setItem('adminToken', this.token);
      localStorage.setItem('adminUser', JSON.stringify(data.data.user));
    }
    return data;
  }

  async getStats() {
    const res = await fetch(`${API_BASE}/dashboard/stats`, this._auth());
    return res.json();
  }

  async getChartData(days = 7) {
    const res = await fetch(`${API_BASE}/dashboard/chart-data?days=${days}`, this._auth());
    return res.json();
  }

  async getUsers(params = {}) {
    const qs = new URLSearchParams(params).toString();
    const res = await fetch(`${API_BASE}/users?${qs}`, this._auth());
    return res.json();
  }

  async getPlaces() {
    const res = await fetch(`${API_BASE}/places`, this._auth());
    return res.json();
  }

  async getVideos() {
    const res = await fetch(`${API_BASE}/videos`, this._auth());
    return res.json();
  }

  async getContributions() {
    const res = await fetch(`${API_BASE}/contributions`, this._auth());
    return res.json();
  }

  async updateUser(id, data) {
    const res = await fetch(`${API_BASE}/users/${id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json', ...this._authHeaders() },
      body: JSON.stringify(data),
    });
    return res.json();
  }

  _auth() {
    return { headers: this._authHeaders() };
  }

  _authHeaders() {
    return { 'Authorization': `Bearer ${this.token}` };
  }
}

export const api = new ApiService();
