<script setup lang="ts">
/**
 * SOWTEE Agent Dashboard
 * Main entry point for the agentic AAC platform.
 * Minimal home page with centered logo and skill cards.
 */

import { Settings, Mic, MessageSquare, Mail } from 'lucide-vue-next'
const appStore = useAppStore()
const api = useApi()
const camera = useCamera()
const tts = useTTS()
const eyeGaze = useEyeGaze()
const gazeController = useGazeController()
const speech = useSpeechRecognition()
const minimalNav = useMinimalNavigation()
const { t } = useI18n()

// Refs for gaze targets
const speakingCardRef = ref<HTMLElement | null>(null)

// Refs for video/canvas
const videoRef = ref<HTMLVideoElement | null>(null)
const canvasRef = ref<HTMLCanvasElement | null>(null)

// Available skills
const skills = ref<Array<{
  skill_id: string
  name: string
  description: string
  icon: string
  status: string
}>>([])

// Loading state
const isLoading = ref(true)
const loginName = ref('')

// Connect camera refs
watch(videoRef, (el) => camera.setVideoRef(el))
watch(canvasRef, (el) => camera.setCanvasRef(el))

// Watch for webgazer camera changes and restart camera if needed
watch(
  () => appStore.webgazerCameraId,
  async (newCameraId) => {
    if (camera.state.isActive && newCameraId !== camera.state.selectedDeviceId) {
      await camera.selectCamera(newCameraId || '')
    }
  }
)

// Initialize
onMounted(async () => {
  loginName.value = appStore.userName

  // Use the selected webgazer camera for eye tracking
  const webgazerCameraId = appStore.getCameraForPurpose('webgazer')
  await camera.startCamera('environment', webgazerCameraId || undefined)
  tts.initialize()
  
  // Load available skills
  await loadSkills()
  
  // Add keyboard listeners
  window.addEventListener('keydown', handleKeyDown)
  window.addEventListener('resize', updateTargetBounds)
  
  // Initialize minimal navigation
  await nextTick()
  setupMinimalNavigation()
  
  // Setup gaze controller callbacks
  gazeController.onSelect((targetId) => {
    if (targetId === 'speaking-card') {
      openSkill('speaking')
    } else if (targetId === 'done-calibration') {
      completeCalibration()
    }
  })
  
  // Handle Gaze Mode initialization
  if (appStore.interactionMode === 'eye_gaze') {
    if (appStore.eyeGazeCalibrated) {
      await eyeGaze.startTracking()
      gazeController.start()
      await nextTick()
      registerGazeTargets()
    } else {
      // Start implicit calibration automatically if not calibrated
      await startCalibration()
    }
  }
  
  // Listen for clicks for implicit calibration
  window.addEventListener('click', handleCalibrationClick)
})

/**
 * Setup minimal keyboard navigation for index page
 */
function setupMinimalNavigation() {
  // Register speaking card as navigable item
  if (speakingCardRef.value) {
    minimalNav.registerItem({
      id: 'speaking-card',
      element: speakingCardRef.value,
      action: () => openSkill('speaking'),
      priority: 10
    })
  }
}

// Watch for speaking card ref changes
watch(speakingCardRef, () => {
  if (minimalNav.navigableItems.value.length === 0) {
    nextTick(() => setupMinimalNavigation())
  }
})

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeyDown)
  window.removeEventListener('resize', updateTargetBounds)
  window.removeEventListener('click', handleCalibrationClick)
  gazeController.stop()
  gazeController.clearTargets()
  // Clean up minimal navigation
  minimalNav.clearFocus()
})

function updateTargetBounds() {
  if (speakingCardRef.value && appStore.interactionMode === 'eye_gaze') {
     registerGazeTargets()
  }
}

/**
 * Handle ref update for speaking card to ensure registration
 */
function setSpeakingCardRef(el: any) {
  speakingCardRef.value = el as HTMLElement
  if (el && appStore.interactionMode === 'eye_gaze') {
    registerGazeTargets()
  }
}

/**
 * Register all gaze targets
 */
function registerGazeTargets() {
  if (speakingCardRef.value) {
    gazeController.registerTarget('speaking-card', speakingCardRef.value, 100, {
       hitBounds: {
          top: 0,
          left: 0,
          width: window.innerWidth * 0.6, // Magnet: Left 60% of screen
          height: window.innerHeight
       }
    })
  }
}

/**
 * Load available skills from API
 */
async function loadSkills() {
  isLoading.value = true
  try {
    skills.value = await api.getAvailableSkills()
  } catch (error) {
    console.error('Failed to load skills:', error)
    // Fallback to default skills
    skills.value = [
      {
        skill_id: 'speaking',
        name: 'Speaking',
        description: 'Type using letter cards and speak with AI-powered communication',
        icon: 'speaking',
        status: 'active',
      },
    ]
  } finally {
    isLoading.value = false
  }
}

/**
 * Navigate to a skill
 */
function openSkill(skillId: string) {
  if (skillId === 'speaking') {
    navigateTo('/speaking')
  }
}

// Watch for interaction mode changes
watch(() => appStore.interactionMode, async (mode) => {
  console.log('[EyeGaze] Interaction mode changed to:', mode)
  if (mode === 'eye_gaze') {
    await eyeGaze.initialize()
    if (!appStore.eyeGazeCalibrated && !eyeGaze.state.useMouseFallback) {
      await startCalibration()
    } else {
      await eyeGaze.startTracking()
      gazeController.start()
      await nextTick()
      registerGazeTargets()
    }
  } else {
    eyeGaze.stopTracking()
    eyeGaze.stopImplicitCalibration()
    gazeController.stop()
  }
})

/**
 * Start calibration workflow
 */
async function startCalibration() {
  appStore.eyeGazeCalibrated = false
  gazeController.stop() // Stop snapping/interaction during calibration
  
  await eyeGaze.startTracking()
  eyeGaze.startImplicitCalibration()
}

/**
 * Handle global clicks for implicit calibration
 */
function handleCalibrationClick(e: MouseEvent) {
  if (eyeGaze.state.isImplicitCalibration) {
    eyeGaze.recordCalibrationClick(e.clientX, e.clientY)
  }
}

/**
 * Complete implicit calibration
 */
function completeCalibration() {
  eyeGaze.stopImplicitCalibration()
  appStore.eyeGazeCalibrated = true
  
  // Start gaze controller for interaction
  gazeController.start()
  nextTick(() => {
    registerGazeTargets()
  })
}

// Watch for new transcribed speech and add to store
watch(speech.conversationHistory, async (history, oldHistory) => {
  if (history.length > 0 && history.length !== oldHistory?.length) {
    const lastEntry = history[history.length - 1]
    if (lastEntry.speaker === 'other') {
      appStore.addHeardSpeech(lastEntry.text)
    }
  }
}, { deep: true })

/**
 * Handle keyboard input
 */
function handleKeyDown(e: KeyboardEvent) {
  if (appStore.settingsExpanded) return
  if (document.activeElement?.tagName === 'INPUT') return
  
  // Let minimal navigation handle arrow keys and tab
  if (e.code.startsWith('Arrow') || e.key === 'Tab') {
    // Minimal navigation will handle these
    return
  }
  
  // Let minimal navigation handle Shift key for clicking
  if (e.key === 'Shift') {
    // Minimal navigation will handle this
    return
  }
  
  // Legacy support - number keys
  const numMatch = e.code.match(/^Digit(\d)$/)
  if (numMatch) {
    const index = parseInt(numMatch[1]) - 1
    if (index >= 0 && index < skills.value.length) {
      e.preventDefault()
      openSkill(skills.value[index].skill_id)
    }
  }
  
  // Escape to clear focus
  if (e.key === 'Escape') {
    e.preventDefault()
    minimalNav.clearFocus()
  }
}

/**
 * Toggle settings panel
 */
function toggleSettings() {
  appStore.toggleSettings()
}

function loginWithName() {
  const name = loginName.value.trim()
  if (!name) return
  appStore.loginWithName(name)
}
</script>

<template>
  <div class="home">
    <!-- Hidden video/canvas for camera -->
    <video
      ref="videoRef"
      class="hidden"
      autoplay
      playsinline
      muted
    />
    <canvas ref="canvasRef" class="hidden" />

    <!-- Calibration Controls (Implicit System) -->
    <div v-if="eyeGaze.state.isImplicitCalibration" class="fixed bottom-8 left-0 right-0 z-50 flex flex-col items-center gap-4 pointer-events-none">
      <div class="bg-black/80 text-white px-6 py-3 rounded-full backdrop-blur-md text-lg font-medium border border-white/10 shadow-xl pointer-events-auto">
        {{ t('home.calibration.title') }}
      </div>
      <button 
        class="bg-aac-highlight hover:bg-aac-highlight/80 text-white px-8 py-3 rounded-full text-xl font-bold shadow-lg transition-transform active:scale-95 pointer-events-auto"
        @click="completeCalibration"
      >
        {{ t('home.calibration.done') }}
      </button>
    </div>

    <!-- Gaze Cursor -->
    <GazeCursor
      :position="gazeController.state.snappedPosition || eyeGaze.state.gazePosition"
      :dwell-progress="gazeController.state.dwellProgress"
      :is-on-target="gazeController.state.currentTargetId !== null"
      :is-selecting="gazeController.state.isSelecting"
      :is-locked="gazeController.state.isLocked"
      :target-bounds="gazeController.state.currentTargetBounds"
      :visible="appStore.interactionMode === 'eye_gaze' && ((gazeController.state.isActive) || eyeGaze.state.isImplicitCalibration)"
    />

    <!-- Profile Button -->
    <NuxtLink to="/profile" class="profile-btn" :title="$t('profile.title')">
      <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
        <circle cx="12" cy="7" r="4"/>
      </svg>
    </NuxtLink>

    <div class="identity-login" v-if="!appStore.userName">
      <input
        v-model="loginName"
        type="text"
        placeholder="Login with your name"
        @keydown.enter.prevent="loginWithName"
      >
      <button @click="loginWithName">Login</button>
    </div>

    <div class="identity-active" v-else>
      {{ appStore.userName }}
    </div>

    <!-- Learning Dashboard Button -->
    <NuxtLink to="/learning" class="learning-btn" title="Learning Dashboard">
      <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <path d="M22 12h-4l-3 9L9 3l-3 9H2"/>
      </svg>
    </NuxtLink>

    <!-- Settings Toggle Button -->
    <button
      class="settings-btn"
      :class="{ 'settings-btn--active': appStore.settingsExpanded }"
      @click="toggleSettings"
    >
      <Settings :size="24" />
    </button>

    <!-- Settings Sidebar Panel -->
    <Transition name="slide-settings">
      <SettingsSidebar v-if="appStore.settingsExpanded" />
    </Transition>

    <!-- Keyboard Navigation Hint -->
    <div v-if="!appStore.settingsExpanded" class="keyboard-nav-hint">
      Use arrow keys to navigate • Shift to click • Tab to cycle
    </div>

    <!-- Main Content - Centered -->
    <div class="home__content">
      <!-- Logo -->
      <div class="home__logo">
        <img 
          src="~/assets/css/logo/sowteeLogo.png" 
          alt="SOWTEE Logo" 
          class="home__logo-image"
        />
      </div>

      <!-- Skills Grid (Spaced Out) -->
      <div class="skills-grid">
        <div v-if="isLoading" class="skills-loading">
          <div class="animate-spin w-8 h-8 border-4 border-aac-highlight border-t-transparent rounded-full" />
        </div>
        
        <template v-else>
          <!-- Speaking Skill Card (Primary/Highlighted) -->
          <button
            :ref="setSpeakingCardRef"
            class="skill-card skill-card--primary navigable-item"
            :class="{
              'skill-card--gaze-target': appStore.interactionMode === 'eye_gaze',
              'skill-card--gaze-active': gazeController.state.currentTargetId === 'speaking-card'
            }"
            @click="openSkill('speaking')"
          >
            <div class="skill-card__icon-wrapper skill-card__icon-wrapper--primary">
              <Mic :size="48" />
            </div>
            <h3 class="skill-card__name">{{ t('home.skills.speaking.title') }}</h3>
            <p class="skill-card__desc">{{ t('home.skills.speaking.desc') }}</p>
            
            <!-- Simple line progress bar below content -->
            <div 
              v-if="gazeController.state.currentTargetId === 'speaking-card'"
              class="skill-card__progress-bar"
            >
              <div 
                class="skill-card__progress-fill"
                :style="{ width: `${gazeController.state.dwellProgress * 100}%` }"
              />
            </div>
          </button>

          <!-- Email Skill Card (Coming Soon) -->
          <button class="skill-card skill-card--disabled" disabled>
            <div class="skill-card__icon-wrapper">
              <Mail :size="40" />
            </div>
            <h3 class="skill-card__name">{{ t('home.skills.email.title') }}</h3>
            <p class="skill-card__desc">{{ t('home.skills.email.desc') }}</p>
          </button>

          <!-- Social Media Skill Card (Coming Soon) -->
          <button class="skill-card skill-card--disabled" disabled>
            <div class="skill-card__icon-wrapper">
              <MessageSquare :size="40" />
            </div>
            <h3 class="skill-card__name">{{ t('home.skills.social.title') }}</h3>
            <p class="skill-card__desc">{{ t('home.skills.social.desc') }}</p>
          </button>
        </template>
      </div>

      <!-- Keyboard hint -->
      <p class="home__hint">
        {{ t('home.hint') }}
      </p>
    </div>

    <!-- Recent Sentences (subtle at bottom) -->
    <div v-if="appStore.sentenceHistory.length > 0" class="recent-sentences">
      <div class="recent-sentences__items">
        <button
          v-for="sentence in appStore.sentenceHistory.slice(0, 3)"
          :key="sentence"
          class="recent-sentence"
          @click="tts.speak(sentence)"
        >
          {{ sentence }}
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.identity-login {
  position: fixed;
  top: 1rem;
  left: 50%;
  transform: translateX(-50%);
  z-index: 35;
  display: flex;
  gap: 8px;
  padding: 6px;
  border-radius: 12px;
  border: 1px solid rgba(var(--aac-surface), 0.9);
  background: rgba(var(--aac-card), 0.95);
}

.identity-login input {
  background: transparent;
  border: 1px solid rgba(var(--aac-surface), 1);
  color: rgb(var(--aac-text));
  border-radius: 8px;
  padding: 8px 10px;
  min-width: 210px;
}

.identity-login button {
  border: 1px solid rgba(var(--aac-highlight), 0.7);
  color: rgb(var(--aac-highlight));
  background: rgba(var(--aac-highlight), 0.12);
  border-radius: 8px;
  padding: 8px 12px;
  font-weight: 600;
}

.identity-active {
  position: fixed;
  top: 1rem;
  left: 50%;
  transform: translateX(-50%);
  z-index: 35;
  padding: 8px 14px;
  border-radius: 999px;
  border: 1px solid rgba(var(--aac-highlight), 0.5);
  color: rgb(var(--aac-highlight));
  background: rgba(var(--aac-card), 0.95);
  font-weight: 600;
}
</style>

<style scoped>
/* Home Page - Minimal Dark Theme */
.home {
  @apply min-h-screen bg-aac-bg;
  @apply flex flex-col items-center justify-center;
  @apply relative;
}

/* Profile Button */
.profile-btn {
  @apply fixed top-6 left-6 z-50;
  @apply w-12 h-12 rounded-xl;
  @apply bg-aac-card text-aac-muted;
  @apply flex items-center justify-center;
  @apply transition-all duration-200;
  @apply hover:bg-aac-surface hover:text-aac-highlight;
  @apply border border-aac-surface;
  text-decoration: none;
}

/* Learning Dashboard Button */
.learning-btn {
  @apply fixed top-6 z-50;
  left: 5.5rem;
  @apply w-12 h-12 rounded-xl;
  @apply bg-aac-card text-aac-muted;
  @apply flex items-center justify-center;
  @apply transition-all duration-200;
  @apply hover:bg-aac-surface hover:text-aac-highlight;
  @apply border border-aac-surface;
  text-decoration: none;
}

/* Settings Button */
.settings-btn {
  @apply fixed top-6 right-6 z-50;
  @apply w-12 h-12 rounded-xl;
  @apply bg-aac-card text-aac-muted;
  @apply flex items-center justify-center;
  @apply transition-all duration-200;
  @apply hover:bg-aac-surface hover:text-aac-text;
  @apply border border-aac-surface;
}

.settings-btn--active {
  @apply bg-aac-highlight text-white border-aac-highlight;
  background-color: rgb(var(--aac-highlight) / 0.8);
}

.settings-btn--active:hover {
    background-color: rgb(var(--aac-highlight) / 0.9);
}

/* Main Content */
.home__content {
  @apply flex flex-col items-center justify-center;
  @apply px-6 w-full max-w-6xl;
}

/* Logo */
.home__logo {
  @apply mb-16;
}

.home__logo-image {
  @apply w-56 h-auto;
  @apply drop-shadow-2xl;
}

/* Skills Grid - Spaced out more */
.skills-grid {
  @apply flex flex-wrap justify-center gap-16;
  @apply mb-12 w-full;
}

.skills-loading {
  @apply flex items-center justify-center py-8;
}

/* Skill Card - Larger */
.skill-card {
  @apply flex flex-col items-center gap-4;
  @apply w-64 h-56 py-8 px-6 rounded-3xl;
  @apply bg-aac-card border-2 border-aac-surface;
  @apply transition-all duration-200;
  @apply cursor-pointer;
}

.skill-card:hover:not(:disabled) {
  @apply bg-aac-surface;
  border-color: rgb(var(--aac-highlight) / 0.5);
  @apply scale-105;
}

.skill-card--primary {
  @apply border-aac-highlight;
  background-color: rgb(var(--aac-highlight) / 0.1);
  box-shadow: 0 0 0 2px rgb(var(--aac-highlight) / 0.3);
}

.skill-card--primary:hover {
  background-color: rgb(var(--aac-highlight) / 0.2);
  @apply scale-105;
}

.skill-card--disabled {
  @apply opacity-30 cursor-not-allowed;
  @apply border-transparent;
  background-color: rgb(var(--aac-card) / 0.5);
}

.skill-card__icon-wrapper {
  @apply w-20 h-20 rounded-2xl;
  @apply bg-aac-surface;
  @apply flex items-center justify-center;
  @apply text-aac-muted;
}

.skill-card__icon-wrapper--primary {
  background-color: rgb(var(--aac-highlight) / 0.2);
  @apply text-aac-highlight;
}

.skill-card__name {
  @apply text-xl font-bold text-aac-text;
}

.skill-card__desc {
  @apply text-sm text-aac-muted text-center leading-relaxed;
}

/* Skill Card - Gaze Mode Styles */
.skill-card--gaze-target {
  @apply relative overflow-visible;
}

.skill-card--gaze-active {
  @apply border-aac-highlight scale-110;
  background-color: rgb(var(--aac-highlight) / 0.2);
  box-shadow: 0 0 40px rgb(var(--aac-highlight) / 0.4);
}

/* Simple line progress bar below skill card */
.skill-card__progress-bar {
  @apply absolute bottom-0 left-0 right-0;
  @apply h-1.5 bg-white/10 rounded-b-2xl overflow-hidden;
}

.skill-card__progress-fill {
  @apply h-full bg-aac-highlight;
  transition: width 0.05s linear;
  box-shadow: 0 0 10px rgb(var(--aac-highlight) / 0.8);
}

/* Hint */
.home__hint {
  @apply text-base text-aac-muted mt-8;
}

.home__hint kbd {
  @apply px-2 py-0.5 rounded;
  @apply bg-aac-surface text-aac-muted;
  @apply mx-1 text-sm;
}

/* Recent Sentences */
.recent-sentences {
  @apply fixed bottom-8 left-1/2 -translate-x-1/2;
  @apply max-w-2xl w-full px-4;
}

.recent-sentences__items {
  @apply flex flex-wrap justify-center gap-3;
}

.recent-sentence {
  @apply px-5 py-2.5;
  @apply bg-aac-card rounded-full;
  @apply text-sm text-aac-muted;
  @apply border border-aac-surface;
  @apply hover:bg-aac-highlight hover:border-aac-highlight hover:text-white;
  @apply transition-all;
}

/* Transitions */
.slide-settings-enter-active,
.slide-settings-leave-active {
  @apply transition-all duration-300;
}

.slide-settings-enter-from,
.slide-settings-leave-to {
  @apply opacity-0 translate-x-full;
}
</style>
