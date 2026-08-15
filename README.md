# Everything 文件搜索操作手册

一份面向日常使用的 [Everything](https://www.voidtools.com/) 中文查询语法手册：操作符、通配符、宏、修饰符、函数大全（支持实时筛选）、大小/日期语法、属性常数，并附实战示例与速查表。单文件 HTML，离线可用。

本仓库同时附带 Docker 部署文件，可在 NAS（群晖 Container Manager / 威联通 Container Station / 任意 Docker 主机）上一键部署为静态网站。

---

## 目录结构

```
Everything操作手册.html   # 手册本体（单文件 HTML）
Dockerfile                 # 基于 nginx:alpine 构建静态站点镜像
docker-compose.yml         # 一键编排（构建 + 端口映射 + 自启）
.github/workflows/docker.yml  # 推送 main 后自动构建多架构镜像到 ghcr.io
README.md                  # 本文件
```

---

## 自动出镜像（GitHub Actions → ghcr.io）

仓库启用了 GitHub Actions：每次向 `main` 分支推送，都会自动用 `docker/build-push-action` 构建 **多架构镜像**（`linux/amd64` + `linux/arm64`，兼容 x86 与 ARM 的 NAS），并推送到 GitHub 容器 registry：

```
ghcr.io/sicnutaolei/everything-search-manual:latest
```

这是 **公开免费** 的（仓库为 public，Actions 不限分钟数），使用内置 `GITHUB_TOKEN` 推送，无需你额外配置 Docker Hub 账号或密钥。构建结果可在仓库 **Packages** 页查看。

> 也兼容私有仓库：`permissions: packages: write` 已配置；若仓库为 private，请将 `docker` 包设为私有后照常使用。

---

## 一、在 NAS 上部署（docker-compose，推荐）

适用于：群晖 Container Manager、威联通 Container Station、Unraid、任意安装了 Docker 的 Linux 主机。

### 方式 A：先 git 克隆再构建（仓库已公开）

```bash
# 1) 克隆仓库
git clone https://github.com/sicnutaolei/everything-search-manual.git
cd everything-search-manual

# 2) 构建并后台启动
docker compose up -d --build
```

启动后访问：`http://<NAS的IP>:8080`

### 方式 B：不克隆仓库，直接远程构建（最省事，无需下载源码）

如果你的 NAS 能访问 GitHub，可直接让 Docker 从仓库构建镜像：

```bash
docker build \
  -t everything-search-manual \
  https://github.com/sicnutaolei/everything-search-manual.git

docker run -d --name everything-manual -p 8080:80 \
  --restart unless-stopped everything-search-manual
```

### 方式 C：直接拉取预构建镜像（推荐，免构建，兼容 ARM）

如果你不想在 NAS 上 `git clone` 或 `docker build`，可直接拉取 GitHub Actions 自动构建好的镜像（已包含最新手册，多架构通用）：

```bash
docker run -d \
  --name everything-manual \
  -p 8080:80 \
  --restart unless-stopped \
  ghcr.io/sicnutaolei/everything-search-manual:latest
```

访问：`http://<NAS的IP>:8080`。仓库更新后，只需 `docker pull ghcr.io/sicnutaolei/everything-search-manual:latest` 再重启即可（配合下方 Watchtower 可全自动）。

> 对应 `docker-compose.yml` 也可改为「纯拉取」模式：删掉 `build: .` 那一段，换成 `image: ghcr.io/sicnutaolei/everything-search-manual:latest`，即可跳过本机构建。

---

## 二、最简方式：docker run 直接挂载（免构建）

如果你只想要这本手册、不想构建镜像，可直接拉取 nginx 并挂载 HTML 文件，
连仓库都不用克隆——只要把 `Everything操作手册.html` 放到 NAS 的某个目录即可。

```bash
docker run -d \
  --name everything-manual \
  -p 8080:80 \
  -v /volume1/docker/everything-manual/Everything操作手册.html:/usr/share/nginx/html/index.html:ro \
  --restart unless-stopped \
  nginx:alpine
```

> 把 `/volume1/docker/everything-manual/` 换成你 NAS 上实际存放该 HTML 的路径。
> 群晖路径通常是 `/volume1/...`，威联通通常是 `/share/...`。

---

## 三、群晖 Container Manager 图形化步骤

1. 打开 **Container Manager** → **项目** → **新增**。
2. 路径选择“从 Git 仓库”或先把仓库下载到共享文件夹后选“现有目录”。
3. 若用 Git 方式：仓库 URL 填 `https://github.com/sicnutaolei/everything-search-manual.git`，Docker Compose 会自动读取 `docker-compose.yml`。
4. 点击 **下一步 / 部署**，等待镜像构建完成。
5. 浏览器访问 `http://<NAS的IP>:8080`。
6. 端口想改成 80？编辑 `docker-compose.yml` 里的 `8080:80` 为 `80:80` 后重新部署即可。

威联通 Container Station 同理：新建应用 → 粘贴 `docker-compose.yml` 内容或选目录 → 部署。

---

## 四、访问与验证

- 浏览器打开 `http://<NAS的IP>:8080`。
- 看到蓝色封面的手册首页即部署成功。
- 在 NAS 防火墙 / 路由器中放行 8080 端口（如需外网访问）；仅内网使用可忽略。

---

## 五、更新手册内容

仓库更新后，在 NAS 上重新拉取并重建：

```bash
cd everything-search-manual
git pull
docker compose up -d --build
```

若用方式 B（远程构建），重新执行一次 `docker build ...` 与 `docker run`（先 `docker rm -f everything-manual`）。

---

## 六、自动更新（Watchtower）

如果你希望**手册一更新、NAS 上的站点自动跟着更新**，可用 [Watchtower](https://containrrr.dev/watchtower/) 监听镜像变化并自动拉取重启。

### 方案 1：单独监控本容器（最简单）

在启动 `everything-manual` 后，再起一个 Watchtower 容器，只监控它：

```bash
docker run -d \
  --name watchtower-everything \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --restart unless-stopped \
  containrrr/watchtower \
  --cleanup --interval 86400 everything-manual
```

- `--interval 86400`：每 24 小时检查一次更新（单位秒）。
- `--cleanup`：更新后自动删掉旧镜像，省空间。
- 仅监控 `everything-manual` 这一个容器，不影响 NAS 上其他容器。

### 方案 2：改用 docker-compose 一起编排（推荐）

在 `docker-compose.yml` 末尾追加 watchtower 服务，一步到位：

```yaml
  watchtower:
    image: containrrr/watchtower
    container_name: watchtower
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    command: --cleanup --interval 86400
    restart: unless-stopped
```

然后 `docker compose up -d` 即可，**所有**由该 compose 管理的容器都会按 `:latest` 标签自动更新。

### 配合方式 C（预构建镜像）最省心

把 `everything-manual` 跑成 `ghcr.io/...:latest`（方式 C），再挂上 Watchtower：

1. 你改完手册推到 `main` → GitHub Actions 自动出新版镜像。
2. 最多 24 小时后，Watchtower 在 NAS 上自动拉取并重启。
3. 全程无需登录 NAS 手动操作，真正的「一劳永逸」。

> 提示：Watchtower 默认只更新带 `:latest` 等「浮动标签」的容器。本文镜像推送的 `latest` 标签正好适用。
> ARM NAS 同样支持：Watchtower 官方镜像含多架构；`everything-manual` 也已是多架构镜像。

---

## 七、常见问题

| 现象 | 排查 |
|------|------|
| 访问 `:8080` 打不开 | 确认容器已运行 `docker ps`；确认 NAS 防火墙/路由器放行 8080；确认 IP 正确 |
| 页面空白/中文乱码 | 手册为 UTF-8，nginx 默认支持；若用挂载方式，确认原 HTML 未被截断 |
| 端口被占用 | 改 `docker-compose.yml` 左侧端口，如 `8090:80` |
| 构建慢 | 首次需拉取 `nginx:alpine`（约 20MB），后续有缓存会很快 |

---

## 许可

手册内容用于学习交流，转载请注明出处。
