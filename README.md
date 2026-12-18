# yygh-parent-helm
本项目是 [yygh-parent](https://github.com/huangruipao/yygh-parent) 的 **GitOps 部署仓库**，
与 ArgoCD + Tekton 配合使用：CI 只改 `values.yaml` 里的镜像 tag，ArgoCD 负责落地。

## 目录结构

```
yygh-parent-helm/
└── charts/
    └── yygh-parent/
        ├── Chart.yaml
        ├── values.yaml            # 唯一的配置来源，CI 只改这里的 image.tag
        └── templates/
            ├── _helpers.tpl
            ├── deployment.yaml    # 遍历 .Values.services 生成 Deployment
            ├── service.yaml       # 每个服务一个 ClusterIP Service
            └── ingress.yaml       # 仅对 ingress.enabled=true 的服务生成
```

## 与 yygh-parent 模块的对应关系

| values 里的 key | 源码模块 | 容器端口 | 说明 |
|---|---|---|---|
| `server-gateway` | `server-gateway/` | 8080 | 网关，对外暴露 Ingress |
| `hospital-manage` | `hospital-manage/` | 8080 | 医院管理后台 |
| `service-hosp` | `service/service-hosp/` | 8080 | 医院服务 |
| `service-cmn` | `service/service-cmn/` | 8080 | 数据字典 |
| `service-user` | `service/service-user/` | 8080 | 用户服务 |
| `service-order` | `service/service-order/` | 8080 | 订单服务 |
| `service-oss` | `service/service-oss/` | 8080 | 对象存储 |
| `service-sms` | `service/service-sms/` | 8080 | 短信服务 |
| `service-statistics` | `service/service-statistics/` | 8080 | 统计服务 |
| `service-task` | `service/service-task/` | 8080 | 定时任务，无对外 Service |

`common/*`、`model`、`service-client/*` 是依赖库，不单独部署。

> **端口说明**：仓库内每个 Dockerfile 都通过 `ENV PARAMS="--server.port=8080 ..."` 强制监听 8080，
> 所以这里所有服务统一 8080（不是课程文档里的 8201/8202 那套）。Chart 通过覆盖 `PARAMS`
> 环境变量控制端口、profile 和 Nacos 地址，不改镜像。

## 部署方式

```bash
# 方式一：ArgoCD（推荐，本仓库就是为此准备）
kubectl apply -f https://raw.githubusercontent.com/huangruipao/yygh-parent-helm/main/argocd/application.yaml

# 方式二：本地 helm 校验 / 手工部署
helm template yygh-parent charts/yygh-parent | kubectl -n his apply -f -
```

## 依赖的集群内中间件（已存在于 `his` 命名空间）

| 组件 | 地址 |
|---|---|
| MySQL | `mysql.his:3306` |
| Redis | `redis-master.his:6379` |
| MongoDB | `mongodb.his:27017` |
| RabbitMQ | `rabbitmq.his:5672` |
| Nacos | `nacos-cs.nacos:8848`（在 `nacos` 命名空间） |

各服务的 `application-prod.yml` 从 Nacos 配置中心读取，需在 Nacos 中预先创建：
`service-hosp-prod.yml`、`service-cmn-prod.yml` … 以及 `server-gateway-prod.yml`。

> 源码 Dockerfile 里写死 `--spring.cloud.nacos.server-addr=his-nacos.his:8848`，
> 本 Chart 默认用 `PARAMS` 覆盖成真实地址；若你想保持原样，把
> `global.hisNacosCompat` 设为 `true`，Chart 会额外创建一个 ExternalName Service `his-nacos`。