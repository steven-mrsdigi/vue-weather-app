<template>
  <v-app>
    <v-main class="weather-bg">
      <v-container class="py-8">
        <!-- Header -->
        <v-row justify="center" class="mb-6">
          <v-col cols="12" md="8" lg="6">
            <div class="text-center mb-6">
              <h1 class="text-h3 font-weight-bold text-white mb-2">
                <v-icon size="48" color="amber" class="mr-2">mdi-weather-sunny</v-icon>
                Weather Forecast
              </h1>
              <p class="text-subtitle-1 text-white">Vue 3 + Vuetify 3 Weather App</p>
            </div>

            <!-- Search Bar -->
            <v-card class="search-card mb-6" elevation="4">
              <v-card-text class="pa-4">
                <v-text-field
                  v-model="searchCity"
                  label="Enter city name"
                  prepend-inner-icon="mdi-magnify"
                  variant="outlined"
                  density="comfortable"
                  hide-details
                  class="mb-2"
                  @keyup.enter="fetchWeather"
                >
                  <template v-slot:append-inner>
                    <v-btn
                      color="primary"
                      variant="flat"
                      :loading="loading"
                      @click="fetchWeather"
                    >
                      Search
                    </v-btn>
                  </template>
                </v-text-field>
                
                <!-- Quick Cities -->
                <div class="d-flex flex-wrap gap-2 mt-3">
                  <v-chip
                    v-for="city in quickCities"
                    :key="city"
                    size="small"
                    variant="outlined"
                    color="primary"
                    class="cursor-pointer"
                    @click="selectCity(city)"
                  >
                    {{ city }}
                  </v-chip>
                </div>
              </v-card-text>
            </v-card>

            <!-- Current Weather Card -->
            <v-fade-transition>
              <v-card
                v-if="currentWeather"
                class="weather-card mb-6"
                elevation="8"
              >
                <v-img
                  height="200"
                  cover
                  :src="getWeatherBg(currentWeather.condition)"
                  class="align-end"
                  gradient="to bottom, rgba(0,0,0,0) 0%, rgba(0,0,0,0.7) 100%"
                >
                  <v-card-title class="text-white">
                    <div class="d-flex align-center justify-space-between">
                      <div>
                        <div class="text-h4 font-weight-bold">{{ currentWeather.city }}</div>
                        <div class="text-subtitle-1">{{ currentWeather.date }}</div>
                      </div>
                      <div class="text-right">
                        <div class="text-h2 font-weight-bold">{{ currentWeather.temp }}°</div>
                        <div class="text-subtitle-1">{{ currentWeather.condition }}</div>
                      </div>
                    </div>
                  </v-card-title>
                </v-img>

                <v-card-text class="pa-6">
                  <!-- Weather Details -->
                  <v-row>
                    <v-col cols="6" sm="3" v-for="(item, index) in weatherDetails" :key="index">
                      <div class="text-center">
                        <v-icon :color="item.color" size="32" class="mb-2">
                          {{ item.icon }}
                        </v-icon>
                        <div class="text-caption text-grey">{{ item.label }}</div>
                        <div class="text-h6 font-weight-bold">{{ item.value }}</div>
                      </div>
                    </v-col>
                  </v-row>

                  <v-divider class="my-4"></v-divider>

                  <!-- Hourly Forecast -->
                  <div class="text-h6 mb-4">24-Hour Forecast</div>
                  <div class="hourly-scroll d-flex overflow-x-auto pb-2">
                    <div
                      v-for="hour in hourlyForecast"
                      :key="hour.time"
                      class="hourly-item text-center px-3"
                    >
                      <div class="text-caption text-grey mb-1">{{ hour.time }}</div>
                      <v-icon :color="hour.iconColor" size="24">{{ hour.icon }}</v-icon>
                      <div class="text-body-2 font-weight-bold mt-1">{{ hour.temp }}°</div>
                    </div>
                  </div>
                </v-card-text>
              </v-card>
            </v-fade-transition>

            <!-- 7-Day Forecast -->
            <v-fade-transition>
              <v-card
                v-if="dailyForecast.length"
                class="forecast-card"
                elevation="4"
              >
                <v-card-title class="py-4">
                  <v-icon color="primary" class="mr-2">mdi-calendar-week</v-icon>
                  7-Day Forecast
                </v-card-title>
                <v-list>
                  <v-list-item
                    v-for="(day, index) in dailyForecast"
                    :key="index"
                    class="py-3"
                  >
                    <template v-slot:prepend>
                      <div class="d-flex align-center" style="width: 100px">
                        <span class="font-weight-medium">{{ day.day }}</span>
                      </div>
                    </template>
                    
                    <div class="d-flex align-center justify-space-between w-100">
                      <div class="d-flex align-center">
                        <v-icon :color="day.iconColor" size="28" class="mr-3">
                          {{ day.icon }}
                        </v-icon>
                        <span class="text-body-1">{{ day.condition }}</span>
                      </div>
                      
                      <div class="d-flex align-center gap-4">
                        <span class="text-blue font-weight-bold">{{ day.minTemp }}°</span>
                        <v-progress-linear
                          :model-value="day.tempRange"
                          :color="day.color"
                          height="6"
                          rounded
                          style="width: 80px"
                        ></v-progress-linear>
                        <span class="text-red font-weight-bold">{{ day.maxTemp }}°</span>
                      </div>
                    </div>
                  </v-list-item>
                </v-list>
              </v-card>
            </v-fade-transition>

            <!-- Error Alert -->
            <v-alert
              v-if="error"
              type="error"
              variant="tonal"
              class="mt-4"
              closable
              @click:close="error = ''"
            >
              {{ error }}
            </v-alert>
          </v-col>
        </v-row>
      </v-container>
    </v-main>
  </v-app>
</template>

<script setup>
import { ref, computed } from 'vue'

// State
const searchCity = ref('Markham')
const loading = ref(false)
const error = ref('')
const currentWeather = ref(null)
const hourlyForecast = ref([])
const dailyForecast = ref([])

// Quick select cities
const quickCities = ['Markham', 'Toronto', 'Vancouver', 'New York', 'London', 'Tokyo']

// Computed weather details
const weatherDetails = computed(() => {
  if (!currentWeather.value) return []
  return [
    { icon: 'mdi-water-percent', label: 'Humidity', value: currentWeather.value.humidity + '%', color: 'blue' },
    { icon: 'mdi-weather-windy', label: 'Wind', value: currentWeather.value.windSpeed + ' km/h', color: 'cyan' },
    { icon: 'mdi-eye', label: 'Visibility', value: currentWeather.value.visibility + ' km', color: 'orange' },
    { icon: 'mdi-gauge', label: 'Pressure', value: currentWeather.value.pressure + ' hPa', color: 'purple' }
  ]
})

// Methods
const selectCity = (city) => {
  searchCity.value = city
  fetchWeather()
}

const fetchWeather = async () => {
  if (!searchCity.value.trim()) {
    error.value = 'Please enter a city name'
    return
  }
  
  loading.value = true
  error.value = ''
  
  try {
    // Simulate API call with mock data
    await new Promise(resolve => setTimeout(resolve, 800))
    
    // Generate mock data based on city
    generateMockData(searchCity.value)
  } catch (err) {
    error.value = 'Failed to fetch weather data'
    console.error(err)
  } finally {
    loading.value = false
  }
}

const generateMockData = (city) => {
  const conditions = [
    { condition: 'Sunny', icon: 'mdi-weather-sunny', iconColor: 'amber', bg: 'https://images.unsplash.com/photo-1601297183305-6df142704ea2?w=800' },
    { condition: 'Cloudy', icon: 'mdi-weather-partly-cloudy', iconColor: 'grey', bg: 'https://images.unsplash.com/photo-1534088568595-a066f410bcda?w=800' },
    { condition: 'Rainy', icon: 'mdi-weather-rainy', iconColor: 'blue', bg: 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?w=800' },
    { condition: 'Snowy', icon: 'mdi-weather-snowy', iconColor: 'cyan', bg: 'https://images.unsplash.com/photo-1491002052546-bf38f186af56?w=800' }
  ]
  
  const randomCondition = conditions[Math.floor(Math.random() * conditions.length)]
  const baseTemp = Math.floor(Math.random() * 20) + 5 // 5-25°C
  
  // Current weather
  currentWeather.value = {
    city: city,
    temp: baseTemp,
    condition: randomCondition.condition,
    date: new Date().toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }),
    humidity: Math.floor(Math.random() * 40) + 40,
    windSpeed: Math.floor(Math.random() * 20) + 5,
    visibility: Math.floor(Math.random() * 10) + 5,
    pressure: Math.floor(Math.random() * 50) + 980,
    bg: randomCondition.bg
  }
  
  // Hourly forecast
  hourlyForecast.value = Array.from({ length: 8 }, (_, i) => {
    const hour = new Date()
    hour.setHours(hour.getHours() + i * 3)
    const hourCondition = conditions[Math.floor(Math.random() * conditions.length)]
    return {
      time: hour.getHours() + ':00',
      temp: baseTemp + Math.floor(Math.random() * 6) - 3,
      icon: hourCondition.icon,
      iconColor: hourCondition.iconColor
    }
  })
  
  // Daily forecast
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
  const today = new Date().getDay()
  dailyForecast.value = Array.from({ length: 7 }, (_, i) => {
    const dayIndex = (today + i - 1 + 7) % 7
    const dayCondition = conditions[Math.floor(Math.random() * conditions.length)]
    const maxTemp = baseTemp + Math.floor(Math.random() * 8) + 2
    const minTemp = baseTemp - Math.floor(Math.random() * 8) - 2
    return {
      day: i === 0 ? 'Today' : days[dayIndex],
      condition: dayCondition.condition,
      icon: dayCondition.icon,
      iconColor: dayCondition.iconColor,
      maxTemp: maxTemp,
      minTemp: minTemp,
      tempRange: 50,
      color: maxTemp > 20 ? 'red' : maxTemp > 10 ? 'orange' : 'blue'
    }
  })
}

const getWeatherBg = (condition) => {
  const bgs = {
    'Sunny': 'https://images.unsplash.com/photo-1601297183305-6df142704ea2?w=800',
    'Cloudy': 'https://images.unsplash.com/photo-1534088568595-a066f410bcda?w=800',
    'Rainy': 'https://images.unsplash.com/photo-1515694346937-94d85e41e6f0?w=800',
    'Snowy': 'https://images.unsplash.com/photo-1491002052546-bf38f186af56?w=800'
  }
  return bgs[condition] || bgs['Sunny']
}

// Initial load
fetchWeather()
</script>

<style scoped>
.weather-bg {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  min-height: 100vh;
}

.search-card {
  border-radius: 16px !important;
  backdrop-filter: blur(10px);
  background: rgba(255, 255, 255, 0.95) !important;
}

.weather-card {
  border-radius: 20px !important;
  overflow: hidden;
}

.forecast-card {
  border-radius: 16px !important;
  background: rgba(255, 255, 255, 0.98) !important;
}

.hourly-scroll {
  scrollbar-width: thin;
  scrollbar-color: #667eea transparent;
}

.hourly-scroll::-webkit-scrollbar {
  height: 6px;
}

.hourly-scroll::-webkit-scrollbar-track {
  background: transparent;
}

.hourly-scroll::-webkit-scrollbar-thumb {
  background-color: #667eea;
  border-radius: 20px;
}

.hourly-item {
  min-width: 60px;
}

.gap-2 {
  gap: 8px;
}

.gap-4 {
  gap: 16px;
}

.cursor-pointer {
  cursor: pointer;
}
</style>
