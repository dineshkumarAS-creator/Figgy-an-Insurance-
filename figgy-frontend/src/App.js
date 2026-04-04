import { BrowserRouter, Routes, Route } from "react-router-dom";
import Profile from "./pages/profile";
import Wallet from "./pages/wallet";
import Policies from "./pages/policies";

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Profile />} />
        <Route path="/wallet" element={<Wallet />} />
        <Route path="/policies" element={<Policies />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;