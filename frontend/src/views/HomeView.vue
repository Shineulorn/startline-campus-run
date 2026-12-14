<template>
  <div class="page">
    <el-card>
      <template #header>后端连通性检查</template>
      <el-button type="primary" :loading="loading" @click="check">
        检查 /api/health
      </el-button>
      <el-alert
        v-if="status"
        :title="status"
        :type="ok ? 'success' : 'error'"
        :closable="false"
        class="mt"
      />
      <pre v-if="raw" class="raw">{{ raw }}</pre>
    </el-card>

    <el-card class="mt">
      <template #header>下一步</template>
      <p>这个页面只验证 Vite 代理和 Servlet 接口是否打通。</p>
      <p>业务页面由前端同学按模块扩展。</p>
    </el-card>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import http from '../api/http'

const loading = ref(false)
const status = ref('')
const ok = ref(false)
const raw = ref('')

async function check() {
  loading.value = true
  status.value = ''
  raw.value = ''
  try {
    const res = await http.get('/health')
    ok.value = res.code === 0
    status.value = ok.value ? '后端已连通：' + res.data.service : (res.msg || '后端返回异常')
    raw.value = JSON.stringify(res, null, 2)
  } catch (e) {
    ok.value = false
    status.value = e.message
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.page {
  max-width: 900px;
  margin: 0 auto;
}

.mt {
  margin-top: 18px;
}

.raw {
  background: #0f172a;
  color: #e2e8f0;
  padding: 12px;
  border-radius: 8px;
  overflow: auto;
  font-size: 12px;
}
</style>
