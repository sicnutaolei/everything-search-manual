# Everything 操作手册 - 静态站点镜像
# 基于 nginx:alpine，体积约 20MB，启动快、资源占用极低，适合 NAS 长期运行
FROM nginx:alpine

# 将手册复制为站点首页（index.html），访问根路径即可直接打开
COPY Everything操作手册.html /usr/share/nginx/html/index.html

# 关闭 nginx 后台守护，让它前台运行，方便 Docker 管理进程生命周期
CMD ["nginx", "-g", "daemon off;"]

EXPOSE 80
