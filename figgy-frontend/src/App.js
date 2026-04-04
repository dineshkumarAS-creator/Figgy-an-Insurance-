import { BrowserRouter, Routes, Route } from "react-router-dom";
import Profile from "./pages/profile";
import Wallet from "./pages/wallet";
import Policies from "./pages/policies";
import ParametricScreen from "./pages/ParametricScreen";        // ← ADD

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Profile />} />
        <Route path="/wallet" element={<Wallet />} />
        <Route path="/policies" element={<Policies />} />
        <Route path="/parametric" element={<ParametricScreen />} />   {/* ← ADD */}
      </Routes>
    </BrowserRouter>
  );
}

export default App;