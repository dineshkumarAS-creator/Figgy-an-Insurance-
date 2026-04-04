import { useEffect, useState } from "react";

function Wallet() {
  const [data, setData] = useState(null);
  const [tab, setTab] = useState("payout");

  useEffect(() => {
    fetch("http://127.0.0.1:5000/wallet/1")
      .then(res => res.json())
      .then(data => setData(data));
  }, []);

  if (!data) return <h2>Loading...</h2>;

  const filtered = data.transactions.filter(t =>
    tab === "payout" ? t.type === "payout" : true
  );

  return (
    <div style={{ padding: "20px", fontFamily: "Arial" }}>

      {/* Header */}
      <h2>My Wallet</h2>

      {/* Balance Card */}
      <div style={{
        background: "#ff6b3d",
        color: "white",
        padding: "20px",
        borderRadius: "15px",
        marginBottom: "20px"
      }}>
        <p>Total Balance</p>
        <h1>₹{data.balance}</h1>
        <p>{data.upi} • verified</p>

        <div style={{ marginTop: "10px" }}>
          <button style={btnWhite}>Withdraw</button>
          <button style={btnWhite}>Edit UPI</button>
        </div>
      </div>

      {/* Tabs */}
      <div style={{
        display: "flex",
        gap: "10px",
        marginBottom: "15px"
      }}>
        <button onClick={() => setTab("payout")} style={tabStyle(tab === "payout")}>
          Payouts
        </button>

        <button onClick={() => setTab("premium")} style={tabStyle(tab === "premium")}>
          Premiums Paid
        </button>

        <button onClick={() => setTab("pending")} style={tabStyle(tab === "pending")}>
          Pending
        </button>
      </div>

      {/* Transactions */}
      {filtered.map((t, i) => (
        <div key={i} style={txnStyle}>
          <div>
            <p><b>{t.reason}</b></p>
            <small>{t.date}</small>
          </div>

          <h3 style={{ color: "green" }}>+₹{t.amount}</h3>
        </div>
      ))}

      {/* Back Button */}
      <button onClick={() => window.location.href="/"} style={{ marginTop: "20px" }}>
        Back
      </button>

    </div>
  );
}

const btnWhite = {
  marginRight: "10px",
  padding: "8px 12px",
  border: "none",
  borderRadius: "8px",
  background: "white",
  color: "#ff6b3d",
  fontWeight: "bold"
};

const tabStyle = (active) => ({
  padding: "10px",
  borderRadius: "8px",
  border: "none",
  background: active ? "#ddd" : "#f5f5f5",
  cursor: "pointer"
});

const txnStyle = {
  display: "flex",
  justifyContent: "space-between",
  padding: "15px",
  border: "1px solid #eee",
  borderRadius: "10px",
  marginBottom: "10px"
};

export default Wallet;