<script setup lang="ts">
import { ref } from "vue";

const count = ref(0);
</script>

<template>
  <main class="box">
    <h1>__TITLE__</h1>
    <button type="button" @click="count++">Count: {{ count }}</button>
  </main>
</template>

<style scoped>
.box { font-family: system-ui, sans-serif; text-align: center; margin-top: 3rem; }
</style>
