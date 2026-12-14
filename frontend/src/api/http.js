import axios from 'axios'

const http = axios.create({
  baseURL: '/api',
  timeout: 10000,
  withCredentials: true
})

http.interceptors.response.use(
  response => response.data,
  error => {
    const message = error.response?.data?.msg || error.message || '请求失败'
    return Promise.reject(new Error(message))
  }
)

export default http
