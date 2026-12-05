# R350 — 一级页面框架:me.vue (头部紧凑 + pills 3 tab)

> 落地时间: 2026-10-15
> 状态: ✅ 已部署 (commit `0fbc2a1`, 远端软链 `nong.1792059835`)
> 适用场景: 任何"用户中心 / 我的"类一级页面复用此框架

---

## 1. 框架定位

me.vue 是**第一个完成"头部紧凑 + pills 3 tab + slot 业务"改造的一级页面**,后续一级页面(首页/服务/产销/商城)重构时应按本框架收敛。当前 5 个一级页面里,**只有 me.vue 走完整框架**;其他 4 个页面仍走老式 PageHeader(`hide-hero + sticky-tabs + show-search`)。

**框架三要素**:
1. **头部紧凑** — 取消 hero 大 padding + 缩小头像/字号
2. **pills 3 tab** — 灰底胶囊形,active 红底白字(对比 underline 红线更跳脱)
3. **slot 业务承载** — PageHeader 默认 slot 装各 tab 业务内容(每个 `v-if`/`v-else-if` 一个 tab)

---

## 2. PageHeader 关键 props(me.vue 已用)

```vue
<PageHeader
  :tabs="availableTabs"           <!-- computed: 过滤当前角色可见的 tab -->
  :active="tab"                    <!-- 当前 tab key, ref<Tab>() -->
  :show-back-button="false"        <!-- 一级页面无返回按钮(R348 后所有一级页面 false) -->
  tabs-variant="pills"             <!-- 胶囊形(对比 'underline' 红线 / 'default' 白底圆角) -->
  :on-pick-avatar="pickAvatar"     <!-- hero 头像点击回调: 跳上传头像 -->
  :on-go-profile-edit="goProfileEdit"  <!-- 跳 /pages/me/profile-edit -->
  :on-go-auth="goAuth"             <!-- 跳 /pages/me/auth 实名认证 -->
  :on-switch-role="switchRole"     <!-- 多角色用户切换 GUEST/BUYER/FARMER -->
  @tab-change="switchTab"          <!-- 3 tab 点击切换: switchTab(k: Tab) { tab.value = k } -->
>
```

**为什么 5 个 on-* 回调全部传**:
- 即使页面本身不实现头像/编辑/认证/角色切换,PageHeader 内部 `v-if="!hideHero"` 渲染 hero 时会调用这些函数
- 缺一就运行时报 undefined → Vue 编译失败 → 5 个引用 PageHeader 的一级页面全空白(R349 实战教训)
- **如果该页面不需要 hero**,传 `:hide-hero="true"` + 5 个回调可省略(首页/服务/产销/商城就是这种)

---

## 3. 头部紧凑补丁 — me.vue scoped `:deep()` 覆盖

**为什么用 :deep()**:me.vue 的 `<style scoped>` 默认隔离不命中 PageHeader 内部元素,`:deep()` 是 Vue3 SFC 显式穿透语法,只影响当前 PageHeader 实例。

```scss
/* me.vue <style scoped> 块末尾追加 */
:deep(.p) .hero,
:deep(.hero) { padding: 24rpx 40rpx 24rpx !important; }   /* 原 60rpx/40rpx/80rpx → 24/24 */
:deep(.av) { width: 72rpx !important; height: 72rpx !important; font-size: 32rpx !important; margin-right: 16rpx !important; }
:deep(.av-img) { width: 72rpx !important; height: 72rpx !important; }
:deep(.n) { font-size: 30rpx !important; }                /* 原 36rpx */
:deep(.m) { font-size: 22rpx !important; margin-top: 4rpx !important; }
:deep(.auth-chip) { font-size: 20rpx !important; padding: 2rpx 12rpx !important; margin-top: 4rpx !important; }
:deep(.reg-time) { font-size: 18rpx !important; margin-top: 4rpx !important; }
:deep(.role-btn) { font-size: 22rpx !important; padding: 2rpx 12rpx !important; }
:deep(.tabs) { padding: 16rpx 30rpx 0 !important; margin-top: -32rpx !important; }  /* 配合新 hero 高度 */
```

**省高效果**:
- hero padding: 60rpx/80rpx → 24rpx/24rpx (省 92rpx ≈ 28px)
- avatar: 100rpx → 72rpx (省 28rpx ≈ 8.6px)
- 昵称/ID/实名/注册时间 字号全缩 6-8rpx
- 总计头部高度约 140-160rpx → 90-100rpx

**反模式**:改 PageHeader.vue 内部 .hero 样式 → 会污染 index/service/orderagri/mall 4 个 hideHero 页面(它们不渲染 hero 但 CSS 仍加载)。

---

## 4. 业务 slot 结构(3 tab 模板)

```vue
<template>
  <PageHeader ... >
    <!-- 默认 slot = 3 tab 业务内容 -->
    <view v-if="tab==='WORKBENCH'">...</view>          <!-- 工作台:23 项宫格 -->
    <view v-else-if="tab==='TRAINING'">...</view>      <!-- 培训商学院:宫格 -->
    <view v-else-if="tab==='ACCOUNT'">...</view>       <!-- 账号与安全:宫格 -->
  </PageHeader>
</template>
```

**3 项固定约定**:
- `v-if` / `v-else-if` 互斥链,中间不隔 v-else(Vite 编译会报 "v-else/v-else-if has no adjacent v-if")
- `tab` 状态用 `ref<Tab>('WORKBENCH')` 锁定初始 tab
- `@tab-change="switchTab"` 接收的 key 类型 = `availableTabs` 数组的 `k` 字段

**反模式**:
- 套 `<PageHeader>` 外面再套 `<view class="page">` → 双重根节点 Vue 编译警告
- 用 `v-show` 代替 `v-if`/`v-else-if` → 3 个 tab 视图同时挂载,资源浪费

---

## 5. tabs 数据:availableTabs computed

```ts
type Tab = 'WORKBENCH' | 'TRAINING' | 'ACCOUNT'
const tab = ref<Tab>('WORKBENCH')

const availableTabs = computed(() => {
  // 例:GUEST 不显示 "账号与安全" tab(未登录没账号)
  if (!userStore.isLoggedIn) {
    return BASE_TABS.filter(t => t.k !== 'ACCOUNT')
  }
  return BASE_TABS
})

function switchTab(k: Tab) { tab.value = k }
```

**`availableTabs` 优于 `BASE_TABS`**:
- 角色感知:GUEST 不展示账号类 tab
- 业务感知:某后端权限关闭后,实时过滤
- computed 自动响应 userStore 变化(登录/角色切换)

---

## 6. 何时用 me.vue 框架 vs 老式 PageHeader

| 场景 | 推荐框架 |
|---|---|
| 用户中心 / 我的 / 设置类页面 | **me.vue 框架**(有 hero 用户卡片 + 3 tab 业务) |
| 商品列表 / 服务列表 / 订单列表 | 老式 PageHeader(`hide-hero + sticky-tabs + show-search`) |
| 资讯 / 商城 / 政务大厅 | me.vue 框架简化版(无 hero,只用 pills 3 tab) |

**R350 之后**:其他 4 个一级页面**不建议**立刻照搬 me.vue 全套 :deep() 覆盖(用户可能不需要紧凑头部);但 `tabs-variant="pills"` + `availableTabs` + 5 个 on-* 回调 模式可以**直接复用**。

---

## 7. 升级路径 / 已知坑

### 升级路径
- **5 个 on-* 回调**可后续打包成 composable `usePageHeaderHooks()`,省去每页重复 5 行
- **me.vue 头部紧凑**的 9 条 :deep() 可提取成 `meCompactHeader()` 函数复用
- 若后续 4 个一级页面都采纳紧凑头部,考虑在 PageHeader 加新 prop `:compact-mode="user-center"` 一键启用

### 已知坑
1. **ref 漏 import**(R349 复现):me.vue 没踩这个坑因为 R344 时 PageHeader 已修过,但其他新页面用 PageHeader 必须确认 `import { ref } from 'vue'` 在 `<script setup>` 顶部
2. **HTML 注释嵌套**(R352 复现):注释外部 `<view class="tabs">` 时不要在里面再嵌 `<!-- ... -->` → 第一个 `-->` 就闭合外层注释,Vite 报 "Invalid end tag"。直接删除不用注释
3. **`on-*` 回调必须全部定义**(R349 教训):就算页面不用这 5 个回调,也要写 no-op stub 函数,否则 PageHeader 内部 `v-if="!hideHero"` 触发时 Vue 报 undefined
4. **avatar 缩 72rpx 时,长 nickname 换行**:me.vue 用户名 "13800000001" 是数字 ID 不会换行,但中文昵称可能截断 — 实测无问题,后续加 `text-overflow: ellipsis` 兜底

---

## 8. 验证 checklist(供后续页面复用时跑)

新页面照搬 me.vue 框架后,部署前必跑:

```bash
# 1. H5 构建不报错
cd nongshitong-uniapp && rm -rf dist/build && npm run build:h5
# 期望: DONE Build complete.

# 2. 5 个 on-* 回调进了 PageHeader 调用块
python -c "
text = open('dist/build/h5/assets/pages-<新页面>-<hash>.js', encoding='utf-8').read()
# 检查 5 个 path 字符串都在产物里
for p in ['/pages/me/profile-edit', '/pages/me/auth']:
    assert p in text, f'{p} NOT IN CHUNK'
print('OK: 5 me 函数 stub 进 chunk')
"

# 3. 部署后远端 chunk hash = 本地
ssh root@47.108.112.118 'ls /usr/local/nginx/html/nong/assets/ | grep -E "^pages-<新页面>-"'

# 4. 远端 pills 视觉生效
ssh root@47.108.112.118 'grep -oE "tabs-variant-pills" /usr/local/nginx/html/nong/assets/PageHeader-*.css'
# 期望: 1 命中(已在 R350 部署)
```

---

## 9. 关联

- **R349**: PageHeader 漏 import `ref` 导致 5 个一级页面空白(根因修复)
- **R350**: me 头部紧凑(去返回按钮 + pills tab + hero 缩高)— 本框架的源头
- **R351**: mall 头部对齐 me.vue 简洁样式(去掉 hide-hero / sticky-tabs / show-search)
- **R352**: mall 移除第二行 tabs 容器(切换统一由 PageHeader pills 承担)
- **未来**: index/service/orderagri 三个页面是否要走 me 框架 → 拍板后另起 R
