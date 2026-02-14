<script setup lang="ts">
/**
 * SOWTEE Main Application Layout
 * Provides base layout for all pages.
 * Eye gaze tracking is controlled by individual pages, not the layout.
 */

const appStore = useAppStore()
const eyeGaze = useEyeGaze()
</script>

<template>
  <div class="min-h-screen bg-aac-bg">
    <!-- Gaze indicator (basic position indicator, pages handle their own gaze cursors) -->
    <!-- Gaze cursor is now handled by pages individually using GazeCursor component -->

    
    <!-- Main content -->
    <slot />
  </div>
</template>
