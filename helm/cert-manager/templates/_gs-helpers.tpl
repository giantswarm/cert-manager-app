{{/*
Before trying to contribute this file to upstream, please read below.
This helpers file contains Giant Swarm specific overrides to helpers defined
in the original upstream _helpers.tpl file.
*/}}

{{/*
Labels that should be added on each resource
*/}}
{{- define "labels" -}}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
giantswarm.io/service-type: "managed"
application.giantswarm.io/team: {{ .Values.global.team | default "shield" | quote }}
{{- if eq (default "helm" .Values.creator) "helm" }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- /* chartName cuts at 63 characters; a label value must also end alphanumeric */}}
helm.sh/chart: {{ regexReplaceAll "[^A-Za-z0-9]+$" (include "chartName" .) "" }}
{{- end -}}
{{- end -}}

{{/*
Override for original helper because Giant Swarm cert-manager chart v2 label selectors are different
*/}}
{{- define "cainjector.name" -}}
{{- printf "%s" (include "cert-manager.name" .) -}}
{{- end -}}

{{/*
Override for original helper because Giant Swarm cert-manager chart v2 label selectors are different
*/}}
{{- define "webhook.name" -}}
{{- printf "%s" (include "cert-manager.name" .) -}}
{{- end -}}

{{/*
CiliumNetworkPolicy ingress rule allowing alloy-metrics to scrape the metrics port.
*/}}
{{- define "cert-manager-app.cnp.metricsIngress" -}}
- fromEndpoints:
    - matchLabels:
        io.kubernetes.pod.namespace: kube-system
        app.kubernetes.io/name: alloy
        app.kubernetes.io/instance: alloy-metrics
  toPorts:
    - ports:
        - port: "9402"
          protocol: TCP
{{- end -}}

{{/*
NetworkPolicy ingress rule allowing alloy-metrics to scrape the metrics port.
*/}}
{{- define "cert-manager-app.np.metricsIngress" -}}
- from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          app.kubernetes.io/name: alloy
          app.kubernetes.io/instance: alloy-metrics
  ports:
    - port: 9402
      protocol: TCP
{{- end -}}

{{/*
Ports of the configured HTTP(S) proxies, one per line.
*/}}
{{- define "cert-manager-app.proxyPorts" -}}
{{- $proxy := deepCopy .Values.cluster.proxy | mustMerge .Values.proxy -}}
{{- $ports := list -}}
{{- range (list $proxy.http $proxy.https) -}}
{{- if . -}}
{{- $url := urlParse . -}}
{{- $port := regexFind ":[0-9]+$" $url.host | trimPrefix ":" -}}
{{- if $port -}}
{{- $ports = append $ports $port -}}
{{- else if eq $url.scheme "https" -}}
{{- $ports = append $ports "443" -}}
{{- else -}}
{{- $ports = append $ports "80" -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- $ports | uniq | join "\n" -}}
{{- end -}}
