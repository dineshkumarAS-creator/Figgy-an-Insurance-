import { useEffect, useState } from "react";

function Policies() {
  const [data, setData] = useState(null);
  const [showCancel, setShowCancel] = useState(false);

  useEffect(() => {
    fetch("http://127.0.0.1:5000/policies/1")
      .then(res => res.json())
      .then(data => setData(data));
  }, []);

  // 🔥 Cancel API
  const handleCancel = async () => {
    const res = await fetch("http://127.0.0.1:5000/policies/cancel", {
      method: "POST"
    });

    const result = await res.json();

    if (res.ok) {
      alert(`Policy cancelled! Refund ₹${result.refund}`);

      // Refresh policies
      fetch("http://127.0.0.1:5000/policies/1")
        .then(res => res.json())
        .then(data => setData(data));

      setShowCancel(false);

    } else {
      alert(result.error);
    }
  };

  if (!data) return <h2>Loading...</h2>;

  return (
    <div style={{ padding: "20px", fontFamily: "Arial" }}>

      <h2>My Policies</h2>

      {/* ACTIVE PLAN */}
      {data.active ? (
        <div style={card}>
          <h3>{data.active.name}</h3>
          <p>Weekly premium: ₹{data.active.premium}</p>
          <p>Max payout: ₹600</p>

          <div style={{ display: "flex", gap: "10px", marginTop: "10px" }}>
            <div style={miniCard}>
              <p>Paid out</p>
              <b>₹438</b>
            </div>

            <div style={miniCard}>
              <p>Claims</p>
              <b>{data.active.claims}</b>
            </div>

            <div style={miniCard}>
              <p>Weeks active</p>
              <b>13</b>
            </div>
          </div>

          <button style={cancelBtn} onClick={() => setShowCancel(true)}>
            Cancel this plan
          </button>
        </div>
      ) : (
        <p>No active plan</p>
      )}

      {/* PAST POLICIES */}
      <h4>Past Policies</h4>
      {data.past.length > 0 ? (
        data.past.map((p, i) => (
          <div key={i} style={pastCard}>
            <p>{p.name}</p>
            <small>Expired</small>
          </div>
        ))
      ) : (
        <p>No past policies</p>
      )}

      {/* BACK */}
      <button onClick={() => window.location.href="/"}>
        Back
      </button>

      {/* CANCEL POPUP */}
      {showCancel && (
        <div style={overlay}>
          <div style={popup}>
            <h3>Cancel Plan</h3>

            <p>Before you cancel:</p>
            <ul>
              <li>No payout for future disruptions</li>
              <li>No refund for current week</li>
              <li>Pending claims will be paid</li>
            </ul>

            <button style={pauseBtn}>Pause instead</button>

            <button style={confirmBtn} onClick={handleCancel}>
              Continue to cancel
            </button>

            <button onClick={() => setShowCancel(false)}>
              Keep my plan
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

// 🎨 STYLES
const card = {
  border: "1px solid #ddd",
  padding: "15px",
  borderRadius: "12px",
  marginBottom: "20px"
};

const miniCard = {
  padding: "10px",
  background: "#f5f5f5",
  borderRadius: "8px",
  textAlign: "center",
  flex: 1
};

const pastCard = {
  padding: "10px",
  border: "1px solid #eee",
  borderRadius: "8px",
  marginBottom: "10px"
};

const cancelBtn = {
  marginTop: "15px",
  background: "red",
  color: "white",
  padding: "10px",
  border: "none",
  borderRadius: "8px",
  width: "100%"
};

const overlay = {
  position: "fixed",
  top: 0,
  left: 0,
  width: "100%",
  height: "100%",
  background: "rgba(0,0,0,0.5)",
  display: "flex",
  justifyContent: "center",
  alignItems: "center"
};

const popup = {
  background: "white",
  padding: "20px",
  borderRadius: "12px",
  width: "300px"
};

const pauseBtn = {
  background: "green",
  color: "white",
  padding: "10px",
  marginBottom: "10px",
  border: "none",
  borderRadius: "8px",
  width: "100%"
};

const confirmBtn = {
  background: "red",
  color: "white",
  padding: "10px",
  border: "none",
  borderRadius: "8px",
  width: "100%",
  marginBottom: "10px"
};

export default Policies;