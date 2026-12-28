{{ define "hanois.pod" }}
metadata:
  labels:
    app: {{ .id }}
spec:
  serviceAccountName: {{ .id }}
  automountServiceAccountToken: false
  {{ if .scheduled }}
  restartPolicy: Never
  {{ end }}
  containers:
    - name: {{ .name }}
      image: "{{ .spec.repository }}:{{ default .root.Values.defaults.tag .spec.tag }}"
      {{ if .scheduled }}
      command: ["/bin/true"]
      {{ end }}
      resources:
        {{- default .root.Values.defaults.resources .spec.resources | toYaml | nindent 8 }}
      {{ if .http }}
      ports:
        - containerPort: 8080
      readinessProbe:
        httpGet:
          port: 8080
          path: {{ ternary "/" "/api/health" (eq .name "web") }}
        {{- default .root.Values.defaults.probe .spec.probe | toYaml | nindent 8 }}
      {{ end }}
      env:
        {{ if eq .name "web" }}
        - name: API_HOST
          value: "{{ .root.Release.Name }}-api"
        {{ end }}
        {{ range $key, $value := .spec.env }}
        - name: {{ $key }}
          value: {{ $value | quote }}
        {{ end }}
        {{ range $key, $ref := .spec.secrets }}
        - name: {{ $key }}
          valueFrom:
            secretKeyRef:
              name: {{ $ref.name }}
              key: {{ $ref.key }}
        {{ end }}
      {{ if ne .name "web" }}
      volumeMounts:
        - name: identity
          mountPath: /var/run/hanois
          readOnly: true
  volumes:
    - name: identity
      {{ if eq .name "api" }}
      {{ if .root.Values.verificationConfigMap }}
      configMap:
        name: {{ .root.Values.verificationConfigMap }}
      {{ else }}
      emptyDir: {}
      {{ end }}
      {{ else }}
      projected:
        sources:
          - serviceAccountToken:
              audience: {{ required "audience required" .root.Values.audience | quote }}
              expirationSeconds: 3600
              path: token
      {{ end }}
      {{ end }}
{{ end }}
