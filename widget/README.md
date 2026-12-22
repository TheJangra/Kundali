# Wardrobe

An iPhone Home Screen widget (iOS 17+) that hangs today's clothes on a rail.

- **Small:** temperature and the main things to wear now.
- **Medium and large:** when to wear each item, plus **Too cold** / **Too warm**.
  Each tap shifts your comfort by 1.5 °C (up to five steps either way) and is remembered.
- From 10 PM it shows tomorrow.

## Install (needs a Mac with Xcode 16 or later)

1. Open `Wardrobe.xcodeproj`.
2. For both targets (Wardrobe and WardrobeWidget), open **Signing & Capabilities** and pick your team.
   Change `com.example.wardrobe` to something of your own; the widget's ID must stay
   the app's ID plus `.widget`.
3. Plug in your iPhone, select it, and press Run. (The phone may ask you to turn on Developer Mode.)
4. In the app, tap **Share my location**.
5. Touch and hold the Home Screen, tap **Edit → Add Widget → Wardrobe**. Allow location if asked again.

With a free Apple ID the app stops opening after 7 days; press Run again to renew it.

## Good to know

- Weather comes from [Open-Meteo](https://open-meteo.com/) (free for non-commercial use, no key).
  Your location, rounded to about 1 km, is sent to it.
- iOS decides when widgets refresh, so weather can lag a little.
- The clothing thresholds are in `WardrobeWidget/Outfit.swift`; the drawings are made by `art/draw.py`.
