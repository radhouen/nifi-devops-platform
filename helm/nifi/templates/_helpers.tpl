{{/*
Expand the name of the chart.
*/}}
{{- define "nifi.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "nifi.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- printf "%s-%s" $name .Values.region.name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Public hostname of NiFi: the ingress host, or the in-cluster service name when the ingress is off.
*/}}
{{- define "nifi.host" -}}
{{- if .Values.ingress.enabled -}}
{{- required "ingress.host is required when ingress.enabled is true" .Values.ingress.host -}}
{{- else -}}
{{- printf "%s.%s.svc.cluster.local" (include "nifi.fullname" .) .Release.Namespace -}}
{{- end -}}
{{- end }}

{{/*
Hostnames NiFi accepts from a proxy. They also become the names on its self-signed certificate.
*/}}
{{- define "nifi.proxyHosts" -}}
{{- $host := include "nifi.host" . -}}
{{- $hosts := list $host (printf "%s:443" $host) -}}
{{- join "," (concat $hosts (.Values.extraProxyHosts | default list)) -}}
{{- end }}

{{/*
Common labels
*/}}
{{- define "nifi.labels" -}}
app.kubernetes.io/name: {{ include "nifi.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/region: {{ .Values.region.name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}
