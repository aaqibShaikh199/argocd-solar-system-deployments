{{/*
Chart name.
*/}}
{{- define "solar-system.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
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
Service-specific labels. The `app` label is kept so existing selectors continue to match.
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

{{/*
Namespace for one microservice.
*/}}
{{- define "solar-system.namespace" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if $svc.enabled }}
apiVersion: v1
kind: Namespace
metadata:
  name: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
{{- end }}
{{- end -}}

{{/*
ServiceAccount for one microservice.
*/}}
{{- define "solar-system.serviceaccount" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and .root.Values.serviceAccount.create $svc.enabled }}
apiVersion: v1
kind: ServiceAccount
metadata:
  name: {{ include "solar-system.serviceAccountName" . }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
  {{- with .root.Values.serviceAccount.annotations }}
  annotations:
    {{- toYaml . | nindent 4 }}
  {{- end }}
automountServiceAccountToken: {{ .root.Values.serviceAccount.automount }}
{{- end }}
{{- end -}}

{{/*
ConfigMap for one microservice.
*/}}
{{- define "solar-system.configmap" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and $svc.enabled $svc.env }}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
data:
  {{- range $key, $value := $svc.env }}
  {{ $key }}: {{ $value | quote }}
  {{- end }}
{{- end }}
{{- end -}}

{{/*
Secret for one microservice.
*/}}
{{- define "solar-system.secret" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and $svc.enabled $svc.secretEnv }}
apiVersion: v1
kind: Secret
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
type: Opaque
stringData:
  {{- range $key, $value := $svc.secretEnv }}
  {{ $key }}: {{ $value | quote }}
  {{- end }}
{{- end }}
{{- end -}}

{{/*
Deployment for one microservice.
*/}}
{{- define "solar-system.deployment" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if $svc.enabled }}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
spec:
  {{- if not .root.Values.autoscaling.enabled }}
  replicas: {{ $svc.replicaCount }}
  {{- end }}
  revisionHistoryLimit: {{ .root.Values.revisionHistoryLimit }}
  selector:
    matchLabels:
      {{- include "solar-system.selectorLabels" . | nindent 6 }}
  strategy:
    {{- toYaml .root.Values.strategy | nindent 4 }}
  template:
    metadata:
      labels:
        {{- include "solar-system.serviceLabels" . | nindent 8 }}
    spec:
      serviceAccountName: {{ include "solar-system.serviceAccountName" . }}
      automountServiceAccountToken: {{ .root.Values.serviceAccount.automount }}
      {{- with .root.Values.global.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .root.Values.podSecurityContext }}
      securityContext:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .root.Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .root.Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .root.Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .root.Values.topologySpreadConstraints }}
      topologySpreadConstraints:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      containers:
        - name: {{ .name }}
          image: {{ include "solar-system.image" (dict "root" .root "svc" $svc) | quote }}
          imagePullPolicy: {{ .root.Values.global.imagePullPolicy }}
          ports:
            - name: http
              containerPort: {{ .root.Values.containerPort }}
              protocol: TCP
          {{- if or $svc.env $svc.secretEnv }}
          envFrom:
            {{- if $svc.env }}
            - configMapRef:
                name: {{ .name }}
            {{- end }}
            {{- if $svc.secretEnv }}
            - secretRef:
                name: {{ .name }}
            {{- end }}
          {{- end }}
          {{- with .root.Values.securityContext }}
          securityContext:
            {{- toYaml . | nindent 12 }}
          {{- end }}
          {{- if .root.Values.probes.startup.enabled }}
          startupProbe:
            httpGet:
              path: {{ .root.Values.probes.startup.path }}
              port: http
            periodSeconds: {{ .root.Values.probes.startup.periodSeconds }}
            failureThreshold: {{ .root.Values.probes.startup.failureThreshold }}
          {{- end }}
          readinessProbe:
            httpGet:
              path: {{ .root.Values.probes.readiness.path }}
              port: http
            initialDelaySeconds: {{ .root.Values.probes.readiness.initialDelaySeconds }}
            periodSeconds: {{ .root.Values.probes.readiness.periodSeconds }}
            timeoutSeconds: {{ .root.Values.probes.readiness.timeoutSeconds }}
            failureThreshold: {{ .root.Values.probes.readiness.failureThreshold }}
          livenessProbe:
            httpGet:
              path: {{ .root.Values.probes.liveness.path }}
              port: http
            initialDelaySeconds: {{ .root.Values.probes.liveness.initialDelaySeconds }}
            periodSeconds: {{ .root.Values.probes.liveness.periodSeconds }}
            timeoutSeconds: {{ .root.Values.probes.liveness.timeoutSeconds }}
            failureThreshold: {{ .root.Values.probes.liveness.failureThreshold }}
          resources:
            {{- toYaml (default .root.Values.resources $svc.resources) | nindent 12 }}
{{- end }}
{{- end -}}

{{/*
Service for one microservice.
*/}}
{{- define "solar-system.service" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if $svc.enabled }}
apiVersion: v1
kind: Service
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
spec:
  type: {{ $svc.service.type }}
  selector:
    {{- include "solar-system.selectorLabels" . | nindent 4 }}
  ports:
    - name: http
      port: {{ $svc.service.port }}
      targetPort: http
      protocol: TCP
      {{- if and (eq $svc.service.type "NodePort") $svc.service.nodePort }}
      nodePort: {{ $svc.service.nodePort }}
      {{- end }}
{{- end }}
{{- end -}}

{{/*
HPA for one microservice.
*/}}
{{- define "solar-system.hpa" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and .root.Values.autoscaling.enabled $svc.enabled }}
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{ .name }}
  minReplicas: {{ .root.Values.autoscaling.minReplicas }}
  maxReplicas: {{ .root.Values.autoscaling.maxReplicas }}
  metrics:
    {{- with .root.Values.autoscaling.targetCPUUtilizationPercentage }}
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: {{ . }}
    {{- end }}
    {{- with .root.Values.autoscaling.targetMemoryUtilizationPercentage }}
    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: {{ . }}
    {{- end }}
{{- end }}
{{- end -}}

{{/*
NetworkPolicy for one microservice.
*/}}
{{- define "solar-system.networkpolicy" -}}
{{- $root := .root -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and .root.Values.networkPolicy.enabled $svc.enabled }}
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
spec:
  podSelector:
    matchLabels:
      {{- include "solar-system.selectorLabels" . | nindent 6 }}
  policyTypes:
    - Ingress
    {{- if eq .name "frontend" }}
    - Egress
    {{- end }}
  ingress:
    {{- if eq .name "frontend" }}
    - ports:
        - protocol: TCP
          port: {{ .root.Values.containerPort }}
    {{- else }}
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: {{ .root.Values.services.frontend.namespace }}
          podSelector:
            matchLabels:
              app: frontend
      ports:
        - protocol: TCP
          port: {{ .root.Values.containerPort }}
    {{- end }}
  {{- if eq .name "frontend" }}
  egress:
    - to:
        - namespaceSelector: {}
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
    {{- range $backend, $backendSvc := .root.Values.services }}
    {{- if and $backendSvc.enabled (ne $backend "frontend") }}
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: {{ $backendSvc.namespace }}
          podSelector:
            matchLabels:
              app: {{ $backend }}
      ports:
        - protocol: TCP
          port: {{ $root.Values.containerPort }}
    {{- end }}
    {{- end }}
  {{- end }}
{{- end }}
{{- end -}}

{{/*
PodDisruptionBudget for one microservice.
*/}}
{{- define "solar-system.pdb" -}}
{{- $svc := index .root.Values.services .name -}}
{{- if and .root.Values.podDisruptionBudget.enabled $svc.enabled (gt (int $svc.replicaCount) 1) }}
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: {{ .name }}
  namespace: {{ $svc.namespace }}
  labels:
    {{- include "solar-system.serviceLabels" . | nindent 4 }}
spec:
  minAvailable: {{ .root.Values.podDisruptionBudget.minAvailable }}
  selector:
    matchLabels:
      {{- include "solar-system.selectorLabels" . | nindent 6 }}
{{- end }}
{{- end -}}
