from flask import Flask, render_template
from wallet import wallet_bp   # ✅ Import API blueprint

app = Flask(__name__)

# ✅ Register API
app.register_blueprint(wallet_bp)

# ---------------- PROFILE DATA ----------------

profile = {
    "name": "Ravi Kumar",
    "location": "T Nagar",
    "incomeType": "Medium income",
    "earnings": 520,
    "hours": 5,
    "deliveries": 12
}

policies = {
    "active": {
        "name": "Smart Saver Plan",
        "premium": 20,
        "payout": 438,
        "claims": 2,
        "weeks": 13
    }
}

# ---------------- PROFILE ----------------

@app.route("/")
def profile_page():
    return render_template(
        "profile.html",
        profile=profile,
        policies=policies
    )

# ---------------- WALLET (UI ONLY) ----------------

@app.route("/wallet")
def wallet_page():
    # 👉 Only load page, data comes from API
    return render_template("wallet.html")

# ---------------- POLICIES ----------------

@app.route("/policies")
def policies_page():
    return render_template("policies.html", policies=policies)

@app.route("/cancel_policy", methods=["POST"])
def cancel_policy():
    if policies["active"]:
        # Note: This won't affect API wallet unless connected later
        policies["active"] = None

    return render_template("policies.html", policies=policies)

# ---------------- RUN APP ----------------

if __name__ == "__main__":
    app.run(debug=True)