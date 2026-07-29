from .settings import *

SECRET_KEY = os.getenv("SECRET_KEY")

{{- if .Values.config.debug }}
DEBUG = True
{{- else }}
DEBUG = False
{{- end }}

ALLOWED_HOSTS = ['{{ join "', '" .Values.config.AllowedHosts }}']

CSRF_TRUSTED_ORIGINS = ['{{ join "', '" .Values.config.CSRFTrustedOrigins }}']

# Helm Chart is designed for PostgreSQL
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': '{{ include "visa-k8s-cloud-provider.databaseName" . }}',
        'USER': os.getenv("PGUSER"),
        'PASSWORD': os.getenv("PGPASSWORD"),
        'HOST': '{{ include "visa-k8s-cloud-provider.databaseHost" . }}',
        'PORT': 5432
    }
}

DJANGO_ENV = 'PROD'
STATIC_URL = "/static/"
LOGIN_REDIRECT_URL = {{ include "visa-k8s-cloud-provider.url" . | quote }}

STATIC_ROOT = os.path.join(BASE_DIR, 'static')

VISA_USER_POD_NAMESPACE = {{ .Values.config.podNamespace | quote }}
VISA_DEFAULT_IMAGE_PULL_POLICY = 'IfNotPresent'
VISA_DEFAULT_DNS_POLICY = "ClusterFirst"
VISA_DEFAULT_DEPLOYMENT_PREFIX = f"visa-{DJANGO_ENV.lower()}-user-pod"
VISA_IMAGE_PULL_SECRET_NAME = None
VISA_IMAGE_PULL_SECRET_NAMESPACE = None

# PUBLIC KEY SETTINGS
VISA_PUBLIC_KEY_NAME = {{ .Values.config.pamKeyConfigMap | default "prod-pam-key" | quote }}
VISA_PUBLIC_KEY_FILENAME = 'public.key'
VISA_PUBLIC_KEY_MOUNT_PATH = '/etc/visa/'

# INSTANCE
VISA_INSTANCE_NAME_PREFIX = {{ .Values.config.instance.namePrefix | quote }}
VISA_INSTANCE_DEFAULT_TIMEZONE = {{ .Values.config.instance.timezone | quote }}

VISA_INSTANCE_PERSISTENCE_STORAGE_CLASS = {{ .Values.config.instance.storageClassName | quote }}
VISA_INSTANCE_PERSISTENCE_ACCESS_MODE = {{ .Values.config.instance.storageAccessMode | default "ReadWriteOnce" | quote }}
VISA_INSTANCE_PERSISTENCE_MOUNT_PATH = {{ .Values.config.instance.storageMountPath | default "/persistence" | quote }}
VISA_STORAGE_MOUNT_PREFIX = {{ .Values.config.instance.storageMountPrefix | default "/investigation-data" | quote }}

# SSO
CUSTOM_SESSION_ENGINE_SSO_PROVIDER_NAME = {{ .Values.config.SSOProviderName | quote }}
LOGIN_URL = {{ printf "/%s/login/" .Values.config.SSOProviderName | quote }}
SSO_PROVIDER_NAME = {{ .Values.config.SSOProviderName | quote }}

# Conditional Email
EMAIL_NOTIFICATIONS = False
{{- if .Values.config.smtp.enabled }}
EMAIL_NOTIFICATIONS = True
EMAIL_HOST = {{ .Values.config.smtp.host | required "smtp.host is required when SMTP is enabled" | quote }}
EMAIL_PORT = {{ .Values.config.smtp.port | quote }}
{{- if .Values.config.smtp.tls }}
EMAIL_USE_TLS = True
{{- else }}
EMAIL_USE_TLS = False
{{- end }}
{{- if not .Values.config.smtp.credentialsSecret }}
EMAIL_HOST_USER = ''
EMAIL_HOST_PASSWORD = ''
{{- end }}
{{- end }}