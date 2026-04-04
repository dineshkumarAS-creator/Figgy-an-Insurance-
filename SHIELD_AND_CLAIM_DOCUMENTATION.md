# Figgy GigShield: Shield & Claim Navigation Documentation

This document provides a comprehensive overview of the **Shield** and **Claim** navigation flows, screen components, and visual aesthetics within the Figgy application.

---

## 1. Shield Navigation Flow

The **Shield** screen (implemented as `ParametricScreen`) is the heart of the application's parametric insurance monitoring. It provides real-time visibility into environmental disruptions and automated claim triggering.

### Screens in the Shield Flow:
1.  **Shield Dashboard (`ParametricScreen`)**: 
    - The main monitoring hub.
    - **Visuals**: Premium Dark Theme (`#0F1117`) with high-contrast Orange (`#D85A30`) accents.
    - **Components**:
        - **Earnings Gap Widget**: Visualizes the difference between expected and actual earnings under the current protection tier.
        - **Real-Time Trigger Grid**: Modular cards for **Rainfall**, **Air Quality (AQI)**, and **Curfew Status**.
        - **Payout Preview Card**: Dynamic calculation of potential payouts based on active disruption hours.
        - **Protection Rule Flow**: A 3-step visual indicator (Disruption -> Verification -> Trigger).
    - **Navigation**:
        - **"Continue to Fraud Verification"** (Visible when disruption is active) -> Navigates to **PoW Token Screen**.
        - **"Manual Claim"** (via `ClaimAlertCard` or footer) -> Navigates to **File Claim Screen**.

2.  **Fraud Verification (`PowTokenScreen`)**:
    - Triggered immediately after a disruption is detected.
    - **Purpose**: Challenges the user to provide a "Proof of Work" token to verify they were indeed active during the disruption.

3.  **Proof of Work Verification (`ProofOfWorkScreen`)**:
    - A technical verification step that checks GPS paths and sensor data.

---

## 2. Claim Navigation Flow

The **Claims** flow manages the lifecycle of a claim from filing to payout or rejection.

### Screens in the Claim Flow:
1.  **Claims History (`ClaimsScreen`)**:
    - A list of all past and active claims.
    - **Visuals**: Clean, light theme with status-based coloring (Green for Paid, Red for Rejected, Orange for Verifying).
    - **Components**:
        - **Expandable Claim Cards**: Users can tap a claim to see a detailed slide-up view.
        - **Verification Logs**: Step-by-step checklist showing progress (GPS check, Log matching, Token issuance).
        - **Hero Payout Box**: Large, bold display of the payout amount and status.
    - **Navigation**:
        - **"Resubmit with better proof"** (on Rejected claims) -> Navigates to **File Claim Screen**.
        - **"Track my claim"** (from Shield alerts) -> Redirects to this screen.

2.  **File Claim (`FileClaimScreen`)**:
    - The UI for manual or resubmission filing.
    - **Components**:
        - **Evidence Upload**: Widgets for uploading photos or screenshots of delivery logs.
        - **Statement Input**: Text field for describing the disruption impact.

3.  **Claim Processing (`ClaimProcessingScreen`)**:
    - A loading/status screen shown while the automated system or blockchain is processing the payout.

---

## 3. Visual & UX Standards

| Element | Specification |
| :--- | :--- |
| **Typography** | Primarily **Outfit** (Google Font) for a modern, tech-forward feel. |
| **Colors** | Primary: **Orange (`#D85A30`)**, Success: **Emerald (`#10B981`)**, Warning: **Amber (`#F59E0B`)**. |
| **Layout** | **Bouncing Scroll Physics** and **Animated Size** transitions for a premium experience. |
| **Design Style** | **Bento-box inspired cards** with subtle borders (`#2D3148` in dark mode) and soft shadows. |

---

## 4. Component Mapping

| Screen | Key Widgets | Responsibility |
| :--- | :--- | :--- |
| **Shield** | `EarningsGapWidget` | Tracks income loss vs protection level. |
| **Shield** | `TriggerCardWidget` | Real-time monitoring of weather/city APIs. |
| **Shield** | `PayoutPreviewCard` | Estimates money "coming" to the user now. |
| **Claims** | `StepTile` | Shows granular verification status (e.g., GPS verified). |
| **Claims** | `StatusChip` | Rapid visual identification of claim state (Paid/Verifying). |

---

## 5. State-Based Transitions

- **All Clear State**: The Shield screen shows "All Clear" with a Green status indicator. The CTA is "View Coverage Details".
- **Disruption State**: Status turns Orange. Trigger cards pulse. "Continue to Fraud Verification" button becomes the primary CTA.
- **Paid State**: Claims screen highlights the amount in Green. "Download Receipt" becomes available.
- **Rejected State**: Highlights "Failure Reason" and provides a "Resubmit" path.
