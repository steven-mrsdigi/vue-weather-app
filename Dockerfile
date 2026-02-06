# 使用 Node 18 作為基礎映像
FROM node:18-alpine AS builder

# 設置工作目錄
WORKDIR /app

# 複製 package.json 並安裝依賴
COPY package*.json ./
RUN npm ci

# 複製源代碼並構建
COPY . .
RUN npm run build

# 使用 Nginx 作為生產環境服務器
FROM nginx:alpine

# 複製構建結果到 Nginx 目錄
COPY --from=builder /app/dist /usr/share/nginx/html

# 複製自定義 Nginx 配置
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 暴露 80 端口
EXPOSE 80

# 啟動 Nginx
CMD ["nginx", "-g", "daemon off;"]
