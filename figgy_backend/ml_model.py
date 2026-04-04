def predict_risk(balance, transactions):

    if balance < 50:
        return "High Risk"

    elif balance < 150:
        return "Medium Risk"

    else:
        return "Low Risk"