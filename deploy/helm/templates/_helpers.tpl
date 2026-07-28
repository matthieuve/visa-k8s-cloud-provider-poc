{{/*
Expand the name of the chart.
*/}}
{{- define "visa-k8s-cloud-provider.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "visa-k8s-cloud-provider.fullname" -}}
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

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "visa-k8s-cloud-provider.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "visa-k8s-cloud-provider.labels" -}}
helm.sh/chart: {{ include "visa-k8s-cloud-provider.chart" . }}
{{ include "visa-k8s-cloud-provider.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "visa-k8s-cloud-provider.selectorLabels" -}}
app.kubernetes.io/name: {{ include "visa-k8s-cloud-provider.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "visa-k8s-cloud-provider.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "visa-k8s-cloud-provider.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Return the application URL.
Uses the first ingress host when ingress is enabled,
otherwise constructs a cluster-local service URL.
*/}}
{{- define "visa-k8s-cloud-provider.url" -}}
{{- if .Values.ingress.enabled -}}
https://{{ (index .Values.ingress.hosts 0).host }}
{{- else -}}
http://{{ include "visa-k8s-cloud-provider.fullname" . }}:{{ .Values.service.port }}
{{- end -}}
{{- end -}}

{{/*
Return the VISA database host.
Uses the MaxIV PostgreSQL expected Service name,
otherwise falls back to postgresql.host.
*/}}
{{- define "visa-k8s-cloud-provider.databaseHost" -}}
{{- if (index .Values "maxiv-postgresql").enabled -}}
{{- printf "%s-postgresql" .Release.Name -}}
{{- else -}}
{{- .Values.postgresql.host | required "postgresql.host should be defined" -}}
{{- end -}}
{{- end -}}

{{/*
Return the VISA database name.
Uses the MaxIV PostgreSQL database name when enabled,
otherwise falls back to postgresql.database.
*/}}
{{- define "visa-k8s-cloud-provider.databaseName" -}}
{{- if (index .Values "maxiv-postgresql").enabled -}}
{{- (index (index .Values "maxiv-postgresql").databases 0).name -}}
{{- else -}}
{{- .Values.postgresql.database | default "visa" -}}
{{- end -}}
{{- end -}}

{{/*
Return the PostgreSQL credentials secret name.
Uses the MaxIV (Zalando PGO) secret naming convention when enabled,
otherwise falls back to postgresql.existingSecret.
*/}}
{{- define "visa-k8s-cloud-provider.postgresqlSecretName" -}}
{{- if (index .Values "maxiv-postgresql").enabled -}}
{{- printf "%s.%s-postgresql.credentials.postgresql.acid.zalan.do" (include "visa-k8s-cloud-provider.databaseName" .) .Release.Name -}}
{{- else -}}
{{- .Values.postgresql.existingSecret | required "postgresql.existingSecret should be defined" -}}
{{- end -}}
{{- end -}}