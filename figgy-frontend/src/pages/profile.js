import { useEffect, useState } from "react";

function Profile() {
  const [data, setData] = useState(null);

  useEffect(() => {
    fetch("http://127.0.0.1:5000/profile/1")
      .then(res => res.json())
      .then(data => setData(data));
  }, []);

  if (!data) return <h2>Loading...</h2>;

  return (
    <div style={{ padding: "20px", fontFamily: "Arial" }}>

      {/* Header */}
      <h2>Profile</h2>

      {/* User Info */}
      <div style={{
        display: "flex",
        alignItems: "center",
        marginBottom: "20px"
      }}>
        <div style={{
          width: "50px",
          height: "50px",
          borderRadius: "50%",
          background: "#eee",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          marginRight: "10px"
        }}>
          {data.name[0]}
        </div>

        <div>
          <h3>{data.name}</h3>
          <p>{data.location} - {data.incomeType}</p>
        </div>
      </div>

      {/* Stats */}
      <div style={{
        display: "flex",
        gap: "10px",
        marginBottom: "20px"
      }}>
        <div style={cardStyle}>
          <p>Earnings</p>
          <h3>₹{data.stats.earnings}</h3>
        </div>

        <div style={cardStyle}>
          <p>Hours</p>
          <h3>{data.stats.hours}</h3>
        </div>

        <div style={cardStyle}>
          <p>Deliveries</p>
          <h3>{data.stats.deliveries}</h3>
        </div>
      </div>

      {/* Quick Actions */}
      <h4>Quick Access</h4>

      <div style={{
        display: "grid",
        gridTemplateColumns: "1fr 1fr",
        gap: "10px"
      }}>
        <div style={cardStyle} onClick={() => window.location.href="/wallet"}>
          <p>Wallet</p>
          <h3>₹{data.wallet.balance}</h3>
        </div>

        <div style={cardStyle} onClick={() => window.location.href="/policies"}>
          <p>My Policies</p>
        </div>

        <div style={cardStyle}>
          <p>Claims History</p>
        </div>

        <div style={cardStyle}>
          <p>UPI Settings</p>
        </div>
      </div>

      {/* Active Plan */}
      <h4 style={{ marginTop: "20px" }}>Active Plan</h4>

      <div style={{
        border: "1px solid #ddd",
        padding: "15px",
        borderRadius: "10px"
      }}>
        <h3>{data.activePlan.name}</h3>
        <p>₹{data.activePlan.premium}/week</p>
        <p>{data.activePlan.coverage}</p>

        <button style={btnStyle}>View Details</button>
      </div>

    </div>
  );
}

const cardStyle = {
  padding: "15px",
  borderRadius: "10px",
  background: "#f5f5f5",
  textAlign: "center",
  cursor: "pointer"
};

const btnStyle = {
  marginTop: "10px",
  padding: "10px",
  border: "none",
  background: "orange",
  color: "white",
  borderRadius: "5px"
};

export default Profile;