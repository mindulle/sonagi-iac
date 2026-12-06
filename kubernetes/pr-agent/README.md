# PR-Agent

GitHub PR 자동 리뷰 웹훅 서비스입니다. `codiumai/pr-agent` 이미지를 그대로 쓰고, LLM 접근은 **OpenAI 호환 엔드포인트** 하나로만 설정합니다.

## 파일

| 파일 | 역할 |
| --- | --- |
| `00-argocd-application.yaml` | ArgoCD Application (`kubernetes/pr-agent` 경로를 동기화) |
| `01-configmap.yaml` | `pr-agent-config` — 엔드포인트/모델 설정 (비밀 아님) |
| `01-secret-template.yaml.example` | `pr-agent-credentials` — GitHub App 키, `OPENAI_KEY` |
| `02-deployment.yaml` | Deployment (값은 아래 ConfigMap/Secret 참조) |
| `03-service-ingress.yaml` | Service + Ingress (`pr-agent.lab.sonagi.space`) |

## LLM 설정

`pr-agent-config` ConfigMap의 키를 바꾸면 됩니다. git에 커밋된 값은 기본값이고, 클러스터에서 직접 수정해도 됩니다.

| ConfigMap 키 | 대응 환경변수 | 의미 |
| --- | --- | --- |
| `OPENAI_API_BASE` | `OPENAI__API_BASE` | OpenAI 호환 `/v1` 엔드포인트 |
| `OPENAI_MODEL` | `CONFIG__MODEL` | 주 모델 (`openai/<model>` 형식) |
| `OPENAI_FALLBACK_MODELS` | `CONFIG__FALLBACK_MODELS` | 폴백 모델 목록 |

ConfigMap이 없거나 키가 비어 있으면 pr-agent 기본값(공식 OpenAI API)을 씁니다. 내부 게이트웨이나 사내 프록시를 쓰려면 이 ConfigMap만 고치면 되고, Deployment는 건드리지 않습니다.

```bash
kubectl -n default get configmap pr-agent-config -o yaml
kubectl -n default edit configmap pr-agent-config
kubectl -n default rollout restart deploy/pr-agent
```

## Secret

```bash
kubectl -n default create secret generic pr-agent-credentials \
  --from-literal=GITHUB_APP_ID=... \
  --from-literal=GITHUB_WEBHOOK_SECRET=... \
  --from-file=GITHUB_PRIVATE_KEY=./pr-agent-private-key.pem \
  --from-literal=OPENAI_KEY=...
```

## Docker Compose 대안

`compose/devops-workloads/docker-compose.yml`의 `pr-agent` 서비스는 같은 값을 `.env.pr-agent`로 받습니다. 기본값은 `https://api.openai.com/v1`입니다.
