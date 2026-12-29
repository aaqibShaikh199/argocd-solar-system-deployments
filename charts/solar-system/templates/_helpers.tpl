{{/*
Chart name.
*/}}
{{- define "solar-system.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Fully qualified app name.
*/}}
{{- define "solar-system.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- printf "%s" $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/*
Common labels.
*/}}
{{- define "solar-system.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app.kubernetes.io/name: {{ include "solar-system.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: {{ .Values.global.partOf }}
{{- end -}}

{{/*
Service-specific labels. The `app` label is kept so existing Service selectors continue to match.
*/}}
{{- define "solar-system.serviceLabels" -}}
{{ include "solar-system.labels" .root }}
app: {{ .name }}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/component: {{ .name }}
{{- end -}}

{{/*
Selector labels.
*/}}
{{- define "solar-system.selectorLabels" -}}
app: {{ .name }}
{{- end -}}

{{/*
ServiceAccount name for a microservice.
*/}}
{{- define "solar-system.serviceAccountName" -}}
{{- if .root.Values.serviceAccount.create -}}
{{- printf "%s" .name -}}
{{- else -}}
default
{{- end -}}
{{- end -}}

{{/*
Fully qualified image reference.
*/}}
{{- define "solar-system.image" -}}
{{- $registry := .root.Values.global.imageRegistry | default "" -}}
{{- $repository := .svc.image.repository -}}
{{- $tag := .svc.image.tag | default .root.Values.global.imageTag -}}
{{- if $registry -}}
{{- printf "%s/%s:%s" $registry $repository $tag -}}
{{- else -}}
{{- printf "%s:%s" $repository $tag -}}
{{- end -}}
{{- end -}}
