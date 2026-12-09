{{- define "url-shortener.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "url-shortener.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "url-shortener.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "url-shortener.labels" -}}
helm.sh/chart: {{ include "url-shortener.chart" . }}
{{ include "url-shortener.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "url-shortener.selectorLabels" -}}
app.kubernetes.io/name: {{ include "url-shortener.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "url-shortener.backend.fullname" -}}
{{- printf "%s-backend" (include "url-shortener.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "url-shortener.frontend.fullname" -}}
{{- printf "%s-frontend" (include "url-shortener.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "url-shortener.backend.labels" -}}
{{ include "url-shortener.labels" . }}
app.kubernetes.io/component: backend
{{- end }}

{{- define "url-shortener.frontend.labels" -}}
{{ include "url-shortener.labels" . }}
app.kubernetes.io/component: frontend
{{- end }}

{{- define "url-shortener.backend.selectorLabels" -}}
{{ include "url-shortener.selectorLabels" . }}
app.kubernetes.io/component: backend
{{- end }}

{{- define "url-shortener.frontend.selectorLabels" -}}
{{ include "url-shortener.selectorLabels" . }}
app.kubernetes.io/component: frontend
{{- end }}

{{- define "url-shortener.backend.env" -}}
{{- range $key, $value := .Values.backend.env }}
- name: {{ $key }}
  value: {{ $value | quote }}
{{- end }}
{{- end }}
