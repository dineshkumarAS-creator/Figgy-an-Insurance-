# Simple ML-like model (rule-based classification)

def predict_claim(data):
    """
    data = {
        "claim_amount": int,
        "user_history": int,
        "policy_type": str
    }
    """

    score = 0

    # Rule 1: Smaller claims are safer
    if data["claim_amount"] <= 50000:
        score += 1

    # Rule 2: Good user history increases trust
    if data["user_history"] >= 2:
        score += 1

    # Rule 3: Premium policy → more trust
    if data["policy_type"] == "premium":
        score += 1

    # Final decision
    if score >= 2:
        return {
            "status": "APPROVED",
            "confidence": f"{score}/3"
        }
    else:
        return {
            "status": "REJECTED",
            "confidence": f"{score}/3"
        }