import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import ApiService, { ApiException } from '../services/apiService';

export default function ParametricScreen() {
  const navigate   = useNavigate();
  const zone       = 'North'; // change if needed

  // ── State ────────────────────────────────────────────────────────────
  const [workerId,          setWorkerId]          = useState(null);
  const [weatherLoading,    setWeatherLoading]    = useState(true);
  const [claimLoading,      setClaimLoading]      = useState(false);
  const [rainMm,            setRainMm]            = useState(null);
  const [aqi,               setAqi]               = useState(null);
  const [disruptionActive,  setDisruptionActive]  = useState(false);
  const [error,             setError]             = useState('');

  // ── On mount: load workerId + weather ────────────────────────────────
  useEffect(() => {
    const id = localStorage.getItem('worker_id');
    setWorkerId(id);
    fetchWeather();
  }, []);

  async function fetchWeather() {
    setWeatherLoading(true);
    try {
      const data = await ApiService.getZoneWeather(zone);
      setRainMm(data.rain_mm_hr);
      setAqi(data.aqi);
      setDisruptionActive(data.disruption_triggered === true);
    } catch (e) {
      setError('Weather fetch failed: ' + e.message);
    } finally {
      setWeatherLoading(false);
    }
  }

  // ── Trigger claim ─────────────────────────────────────────────────────
  async function handleTriggerClaim() {
    if (!workerId || claimLoading) return;
    setClaimLoading(true);
    setError('');
    try {
      const response = await ApiService.triggerAutoClaim(workerId, zone);
      navigate('/claim-processing', {
        state: { claim_id: response.claim_id, mode: 'auto' },
      });
    } catch (e) {
      setError(e instanceof ApiException ? e.message : 'Unexpected error');
    } finally {
      setClaimLoading(false);
    }
  }

  const btnDisabled = !workerId || claimLoading;

  // ── Render ────────────────────────────────────────────────────────────
  return (
    <div style={styles.container}>
      <h2 style={styles.title}>Parametric Insurance</h2>

      {/* ── Weather Card ── */}
      <div style={styles.card}>
        <div style={styles.cardHeader}>
          <span>🌦</span>
          <span style={styles.cardTitle}>Zone Weather — {zone}</span>
        </div>

        {weatherLoading ? (
          <p style={styles.loading}>Loading weather...</p>
        ) : (
          <>
            <div style={styles.metricsRow}>
              <div style={styles.metric}>
                <span style={styles.metricIcon}>💧</span>
                <span style={styles.metricLabel}>Rain</span>
                <span style={styles.metricValue}>
                  {rainMm != null ? `${rainMm.toFixed(1)} mm/hr` : '--'}
                </span>
              </div>
              <div style={styles.metric}>
                <span style={styles.metricIcon}>💨</span>
                <span style={styles.metricLabel}>AQI</span>
                <span style={styles.metricValue}>{aqi ?? '--'}</span>
              </div>
            </div>

            <div style={styles.chipRow}>
              {disruptionActive ? (
                <span style={{ ...styles.chip, ...styles.chipActive }}>
                  ⚠️ DISRUPTION ACTIVE
                </span>
              ) : (
                <span style={{ ...styles.chip, ...styles.chipInactive }}>
                  ✅ No Active Disruption
                </span>
              )}
            </div>
          </>
        )}
      </div>

      {/* ── No worker warning ── */}
      {!workerId && (
        <div style={styles.warning}>
          ⚠️ Please complete registration to trigger a claim.
        </div>
      )}

      {/* ── Error snackbar ── */}
      {error && (
        <div style={styles.snackbar}>{error}</div>
      )}

      {/* ── Trigger button ── */}
      <button
        onClick={handleTriggerClaim}
        disabled={btnDisabled}
        style={{
          ...styles.button,
          ...(btnDisabled ? styles.buttonDisabled : {}),
        }}
      >
        {claimLoading
          ? <span style={styles.spinner}>⏳ Processing...</span>
          : 'Trigger Claim'}
      </button>

      {/* ── Eligibility hint ── */}
      <p style={styles.hint}>
        Payout triggers only if Rain &gt; 40 mm/hr or AQI &gt; 400
      </p>
    </div>
  );
}

// ── Styles ──────────────────────────────────────────────────────────────────
const styles = {
  container:      { maxWidth: 480, margin: '40px auto', padding: '0 20px', fontFamily: 'sans-serif' },
  title:          { fontSize: 22, fontWeight: 700, marginBottom: 20 },
  card:           { background: '#fff', borderRadius: 14, padding: 20, boxShadow: '0 2px 12px rgba(0,0,0,0.1)', marginBottom: 24 },
  cardHeader:     { display: 'flex', alignItems: 'center', gap: 8, marginBottom: 16 },
  cardTitle:      { fontWeight: 700, fontSize: 16 },
  loading:        { textAlign: 'center', color: '#999' },
  metricsRow:     { display: 'flex', justifyContent: 'space-around', marginBottom: 16 },
  metric:         { display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 },
  metricIcon:     { fontSize: 24 },
  metricLabel:    { fontSize: 12, color: '#888' },
  metricValue:    { fontSize: 18, fontWeight: 700 },
  chipRow:        { display: 'flex', justifyContent: 'center' },
  chip:           { padding: '6px 16px', borderRadius: 20, fontWeight: 700, fontSize: 13, border: '1px solid' },
  chipActive:     { background: '#fff0f0', color: '#e53e3e', borderColor: '#e53e3e', animation: 'pulse 0.9s infinite alternate' },
  chipInactive:   { background: '#f5f5f5', color: '#888', borderColor: '#ccc' },
  warning:        { background: '#fff8e1', border: '1px solid #ffc107', borderRadius: 10, padding: '10px 14px', marginBottom: 16, color: '#7a5000', fontSize: 14 },
  snackbar:       { background: '#c53030', color: '#fff', borderRadius: 8, padding: '10px 16px', marginBottom: 14, fontSize: 14 },
  button:         { width: '100%', height: 52, background: '#e53e00', color: '#fff', border: 'none', borderRadius: 12, fontSize: 16, fontWeight: 700, cursor: 'pointer', marginBottom: 12 },
  buttonDisabled: { background: '#ccc', cursor: 'not-allowed' },
  hint:           { textAlign: 'center', fontSize: 12, color: '#888', fontStyle: 'italic' },
  spinner:        { fontSize: 15 },
};