import React, { useEffect, useState } from "react";

function Wallet() {
  const [wallet, setWallet] = useState(null);

  // Fetch wallet data
  useEffect(() => {
    fetch("http://127.0.0.1:5000/wallet/GS-OVVSRL")
      .then(res => res.json())
      .then(data => setWallet(data));
  }, []);

  // Withdraw function
  const withdraw = () => {
    fetch("http://127.0.0.1:5000/wallet/withdraw", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        worker_id: "GS-OVVSRL",
        amount: 100
      })
    })
    .then(res => res.json())
    .then(() => {
      alert("Withdraw successful");
      window.location.reload();
    });
  };

  return (
    <div style={{ padding: "20px" }}>
      <h2>My Wallet</h2>

      {/* Balance */}
      <h1>₹ {wallet?.balance || 0}</h1>

      <button onClick={withdraw}>Withdraw ₹100</button>

      <hr />

      <h3>Transactions</h3>

      {wallet?.transactions?.length === 0 && <p>No transactions</p>}

      {wallet?.transactions?.map((txn, index) => (
        <div key={index} style={{ marginBottom: "10px" }}>
          <p><b>{txn.desc}</b></p>
          <p>{txn.date}</p>
          <p style={{ color: txn.type === "credit" ? "green" : "red" }}>
            {txn.type === "credit" ? "+" : "-"} ₹{txn.amount}
          </p>
        </div>
      ))}
    </div>
  );
}

export default Wallet;