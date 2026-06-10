# Average Speed Tracker 📍⚡

A lightweight, cross-platform mobile application developed using the **Flutter** framework that measures and tracks a user's average movement speed over a fixed 30-second session. The application operates entirely **offline**, utilizing real-time, hardware-computed GPS data to ensure accurate tracking without requiring an active internet connection.

---

## 🚀 Features

* **Offline Functionality:** Operates 100% locally with zero network dependencies.
* **Doppler-Shift Speed Measurement:** Utilizes hardware-computed speed from satellite signals rather than noisy position-difference calculations.
* **Dual Unit Display:** Automatically computes and displays final metrics in both **km/h** and **m/s**.
* **Resource Efficient:** Auto-cancels active GPS streams and timers upon session completion or screen disposal to completely prevent memory leaks and unnecessary battery drain.
* **Robust Error Handling:** Gracefully handles location permission denials and filters out invalid or negative speed readings.

---

## 📊 Technical Specifications

### Target Environment & Development Stack
* **Framework:** Flutter (Dart) `v3.44.1` (Stable Channel)
* **Target SDK:** Android SDK 35
* **Core Plugin:** `geolocator ^13.0.2`
* **Development OS:** Debian GNU/Linux 13 (Trixie)

### Verified Hardware Baseline
The app has been rigorously tested on the following physical baseline:
* **Device:** HUAWEI Y9s (STK-L21)
* **OS:** EMUI 12.0.0 (Android 10)
* **Processor:** HiSilicon Kirin 710F (4x Cortex-A73 + 4x Cortex-A53)
* **RAM:** 6 GB
* **Hardware Sensor:** Built-in GPS/A-GPS (Assisted GPS) Module

---

## 🧮 Speed Calculation Methodology

The application bypasses traditional start-to-end distance formulas to prevent errors caused by non-linear paths (e.g., walking in a circle returning a near-zero velocity). Instead, it captures true movement via continuous stream sampling:

1.  **Stream Initialization:** Fires a location event approximately every second using `LocationAccuracy.high` and a `0` meter distance filter.
2.  **Data Ingestion & Sanitization:** Negative readings are clamped to `0`. Individual $m/s$ values are instantly converted to $km/h$:
    $$\text{speed\_kmh} = \text{speed\_ms} \times 3.6$$
3.  **Averaging:** Collected readings are appended to an internal list. At the 30-second mark, the stream closes, and the final average speed is derived as the arithmetic mean of all instantaneous samples:
    $$\text{Average Speed} = \frac{1}{n} \sum_{i=1}^{n} v_i$$

---

## ⚡ Power & Performance Optimization

* **Battery Footprint:** Continuous high-accuracy GPS consumes roughly 150-300 mW. For a single 30-second window on a standard 4000 mAh battery, this represents a negligible drain of **< 0.003%**.
* **UI Performance:** Avoids redundant rendering cycles. `setState()` is bound strictly to fresh GPS events and absolute timer ticks, keeping UI redraws minimal and fluid.

---

## ⚖️ Advantages & Limitations

### Advantages
* Fully offline architecture.
* Minimalist, ultra-responsive single-screen UI.
* High-precision Doppler speed tracking resistant to coordinate jitter.
* Cross-platform Flutter codebase (iOS-ready design).

### Limitations & Edge Cases
* **Low-Speed Threshold:** Accuracy slightly degrades at speeds $< 1\text{ km/h}$ (near the GPS noise floor).
* **Environmental Obstacles:** Indoor or urban canyon environments can cause multipath errors or delay the initial 30-60 second GPS cold start.
* **Data Ephemerality:** No data persistence; results are cleared upon application closure.
* **Geometric Limits:** Computes horizontal speed only; does not factor in the vertical altitude component.

---

## 🔮 Future Roadmaps
* Implement local data persistence for saving session history.
* Integrate interactive real-time velocity graphs.
* Introduce adaptive accuracy settings to dynamically balance power draw against measurement precision.

---

## 📝 Course Metadata
* **Developer:** Yousef Ali Farouk Mousa
* **Affiliation:** Faculty of Computers and Artificial Intelligence - Fayoum University (Level 3 Computer Science)
* **Course:** Mobile Computing
* **Project Date:** June 11, 2026
