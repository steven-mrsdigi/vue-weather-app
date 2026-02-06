# Vue 3 + Vuetify 3 Weather App

A beautiful weather forecast application built with Vue 3, Vuetify 3, and Vite.

![Vue](https://img.shields.io/badge/Vue-3.4-green)
![Vuetify](https://img.shields.io/badge/Vuetify-3.5-blue)
![Vite](https://img.shields.io/badge/Vite-5.0-purple)

## Features

- 🌤️ Real-time weather display with beautiful gradients
- 🔍 City search with quick select chips
- 📊 Detailed weather metrics (humidity, wind, visibility, pressure)
- 🕐 24-hour forecast with horizontal scrolling
- 📅 7-day forecast with temperature range visualization
- 🎨 Responsive design with Vuetify components
- ⚡ Fast and lightweight with Vite

## Project Structure

```
vue-weather-app/
├── index.html          # Entry HTML file
├── package.json        # Dependencies
├── vite.config.js      # Vite configuration
├── .gitignore         # Git ignore rules
└── src/
    ├── main.js        # App entry point
    └── App.vue        # Main weather component
```

## Quick Start

```bash
# Navigate to project
cd /home/steven/Coding/vue-weather-app

# Install dependencies
npm install

# Start dev server
npm run dev

# Open browser at http://localhost:5173
```

## Build for Production

```bash
npm run build
```

## Technologies Used

- **Vue 3** - Progressive JavaScript framework
- **Vuetify 3** - Material Design component library
- **Vite** - Next generation frontend tooling
- **Material Design Icons** - Beautiful icon set

## Customization

### Adding Real Weather API

Replace the mock data in `fetchWeather()` function with actual API call:

```javascript
// Example with OpenWeatherMap
const API_KEY = 'your-api-key'
const response = await fetch(
  `https://api.openweathermap.org/data/2.5/weather?q=${city}&appid=${API_KEY}&units=metric`
)
const data = await response.json()
```

### Changing Default City

Edit `searchCity` ref in `App.vue`:

```javascript
const searchCity = ref('Your City')
```

## Screenshots

The app features:
- Beautiful gradient background
- City search with autocomplete-style chips
- Current weather card with dynamic background image
- Detailed metrics grid
- Horizontal scrolling hourly forecast
- 7-day forecast with temperature bars

## License

MIT
