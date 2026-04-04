const BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:5000';

class ApiException extends Error {
  constructor(message) {
    super(message);
    this.name = 'ApiException';
  }
}

const ApiService = {

  async getZoneWeather(zone) {
    const res = await fetch(`${BASE_URL}/api/weather/zone/${zone}`);
    const data = await res.json();
    if (!res.ok) throw new ApiException(data.error || 'Failed to fetch weather');
    return data;
  },

  async triggerAutoClaim(workerId, zone) {
    const res = await fetch(`${BASE_URL}/api/claims/auto-trigger`, {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ worker_id: workerId, zone }),
    });
    const data = await res.json();
    if (!res.ok) throw new ApiException(data.error || 'Failed to trigger claim');
    return data;
  },

};

export { ApiException };
export default ApiService;