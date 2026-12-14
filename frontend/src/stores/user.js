import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useUserStore = defineStore('user', () => {
  const user = ref(null)

  function setUser(value) {
    user.value = value
  }

  function clear() {
    user.value = null
  }

  return { user, setUser, clear }
})
