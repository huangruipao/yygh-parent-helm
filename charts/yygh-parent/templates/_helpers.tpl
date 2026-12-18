{{/* 平台级公共标签 */}}
{{- define "yygh.labels" -}}
app.kubernetes.io/part-of: yygh-parent
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end -}}

{{/* 单个服务的标签集合 */}}
{{- define "yygh.serviceLabels" -}}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/instance: {{ .root.Release.Name }}
{{ include "yygh.labels" .root }}
{{- end -}}

{{/* 启动参数：覆盖镜像内 ENV PARAMS，统一端口 / profile / Nacos 地址 */}}
{{- define "yygh.params" -}}
{{- $g := .root.Values.global -}}
{{- $s := .svc -}}
{{- printf "--server.port=%v --spring.profiles.active=%v --spring.cloud.nacos.server-addr=%v --spring.cloud.nacos.config.file-extension=%v %v" $s.containerPort $g.spring.profiles $g.spring.nacosAddr $g.spring.nacosConfigFileExtension ($s.extraParams | default "") -}}
{{- end -}}