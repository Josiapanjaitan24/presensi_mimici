import { memo, useEffect, useState } from "react";
import { createPortal } from "react-dom";
import { getClockHandDegrees } from "../services/api";

export const LoginClockBadge = memo(function LoginClockBadge() {
  const [currentTime, setCurrentTime] = useState(() => new Date());

  useEffect(() => {
    const timer = setInterval(() => setCurrentTime(new Date()), 1000);
    return () => clearInterval(timer);
  }, []);

  const { secDeg, minDeg, hourDeg } = getClockHandDegrees(currentTime);

  return (
    <div
      className="login-clock-badge"
      title={`Waktu Saat Ini: ${currentTime.toLocaleTimeString("id-ID")}`}
    >
      <div className="analog-clock" aria-label="Jam Analog">
        <span className="clock-num num-12">12</span>
        <span className="clock-num num-3">3</span>
        <span className="clock-num num-6">6</span>
        <span className="clock-num num-9">9</span>

        <div
          className="clock-hand hand-hour"
          style={{ transform: `translateX(-50%) rotate(${hourDeg}deg)` }}
        />
        <div
          className="clock-hand hand-minute"
          style={{ transform: `translateX(-50%) rotate(${minDeg}deg)` }}
        />
        <div
          className="clock-hand hand-second"
          style={{ transform: `translateX(-50%) rotate(${secDeg}deg)` }}
        />
        <div className="clock-pin" />
      </div>
    </div>
  );
});

export const NavbarClockCapsule = memo(function NavbarClockCapsule() {
  const [currentTime, setCurrentTime] = useState(() => new Date());
  const [isClockModalOpen, setIsClockModalOpen] = useState(false);

  useEffect(() => {
    const timer = setInterval(() => setCurrentTime(new Date()), 1000);
    return () => clearInterval(timer);
  }, []);

  useEffect(() => {
    if (!isClockModalOpen) return undefined;
    function handleKeyDown(e) {
      if (e.key === "Escape") setIsClockModalOpen(false);
    }
    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, [isClockModalOpen]);

  const { secDeg, minDeg, hourDeg, tanggalHariIni, jamSekarang } =
    getClockHandDegrees(currentTime);

  return (
    <>
      <button
        type="button"
        className="navbar-clock-capsule"
        onClick={() => setIsClockModalOpen(true)}
        title="Klik untuk membuka jam detail"
        aria-haspopup="dialog"
        aria-expanded={isClockModalOpen}
      >
        <div className="capsule-analog-clock" aria-label="Jam Analog">
          <span className="capsule-num num-12">12</span>
          <span className="capsule-num num-3">3</span>
          <span className="capsule-num num-6">6</span>
          <span className="capsule-num num-9">9</span>

          <div
            className="capsule-hand hand-hour"
            style={{ transform: `translateX(-50%) rotate(${hourDeg}deg)` }}
          />
          <div
            className="capsule-hand hand-minute"
            style={{ transform: `translateX(-50%) rotate(${minDeg}deg)` }}
          />
          <div
            className="capsule-hand hand-second"
            style={{ transform: `translateX(-50%) rotate(${secDeg}deg)` }}
          />
          <div className="capsule-pin" />
        </div>

        <div className="capsule-divider" />

        <div className="capsule-info">
          <div className="capsule-time-row">
            <span className="capsule-time">{jamSekarang}</span>
            <span className="capsule-timezone">WIB</span>
          </div>
          <span className="capsule-date">{tanggalHariIni}</span>
        </div>
      </button>

      {isClockModalOpen &&
        typeof document !== "undefined" &&
        createPortal(
          <div
            className="clock-modal-backdrop"
            onClick={() => setIsClockModalOpen(false)}
            role="dialog"
            aria-modal="true"
          >
            <div
              className="clock-modal-card"
              onClick={(e) => e.stopPropagation()}
            >
              <button
                className="clock-modal-close-btn"
                onClick={() => setIsClockModalOpen(false)}
                aria-label="Tutup"
              >
                <svg
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.5"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <line x1="18" y1="6" x2="6" y2="18" />
                  <line x1="6" y1="6" x2="18" y2="18" />
                </svg>
              </button>

              <div className="popout-clock-face">
                <span className="popout-num num-12">12</span>
                <span className="popout-num num-3">3</span>
                <span className="popout-num num-6">6</span>
                <span className="popout-num num-9">9</span>

                <span className="popout-tick tick-1" />
                <span className="popout-tick tick-2" />
                <span className="popout-tick tick-4" />
                <span className="popout-tick tick-5" />
                <span className="popout-tick tick-7" />
                <span className="popout-tick tick-8" />
                <span className="popout-tick tick-10" />
                <span className="popout-tick tick-11" />

                <div
                  className="popout-hand popout-hand-hour"
                  style={{ transform: `translateX(-50%) rotate(${hourDeg}deg)` }}
                />
                <div
                  className="popout-hand popout-hand-minute"
                  style={{ transform: `translateX(-50%) rotate(${minDeg}deg)` }}
                />
                <div
                  className="popout-hand popout-hand-second"
                  style={{ transform: `translateX(-50%) rotate(${secDeg}deg)` }}
                />
                <div className="popout-pin" />
              </div>

              <div className="popout-time-display">
                <span className="popout-digital-time">{jamSekarang}</span>
                <span className="popout-tz-badge">WIB</span>
              </div>
              <p className="popout-full-date">{tanggalHariIni}</p>
            </div>
          </div>,
          document.body,
        )}
    </>
  );
});
