# Certia · Infraestructura como Código

Plataforma web que conecta hogares con técnicos verificados a domicilio. Este repositorio define con
Terraform toda la infraestructura de AWS del diagrama de arquitectura, y la despliega con
GitHub Actions en tres ambientes: **dev**, **qa** y **prod**.

- Región de la plataforma: **us-east-2 (Ohio)**.
- Región auxiliar: **us-east-1** (Esto seria para el WAF y el certificado de CloudFront, y tambien para la copia de los respaldos).

## Estructura

```text
.
├── .github/workflows/
│   ├── validacion-pull-requests.yml   # fmt, validate y Checkov en cada PR
│   └── despliegue-dev.yml             # plan automático; apply y destroy manuales
├── iac/
│   ├── bootstrap/                     # bucket del estado y roles OIDC (se aplica una vez, en local)
│   ├── envs/
│   │   ├── dev/                       # un archivo por módulo: kms.tf, network.tf, ...
│   │   ├── qa/
│   │   └── prod/
│   └── modules/                       # un módulo por componente del diagrama
├── .checkov.yaml
├── .terraform-docs.yml
└── README.md
```

Cada ambiente llama a los mismos módulos y solo cambia en parámetros. Cada módulo vive en su
propio archivo del ambiente (`iac/envs/<ambiente>/<modulo>.tf`), con su llamada, sus variables y sus
salidas, para que dos integrantes no editen el mismo archivo.

## Ramas y ambientes

| Rama | Environment de GitHub | Rol de AWS |
| --- | --- | --- |
| `development` | `dev` | `certia-github-deploy-dev` |
| `qa` | `qa` | `certia-github-deploy-qa` |
| `main` | `prod` | `certia-github-deploy-prod` |

Flujo: rama `feat/<tema>` → pull request hacia `development` → revisión de otro integrante → merge.
Los cambios se promueven con pull requests de `development` a `qa` y de `qa` a `main`.

## Despliegue sin costos permanentes

- Un push a `development` solo ejecuta `validate` y `plan`: **no crea recursos**.
- `apply` y `destroy` se lanzan a mano desde **Actions → Despliegue dev → Run workflow**.
- La infraestructura se enciende solo para obtener evidencia y se destruye el mismo día. Cada
  ejecución guarda su registro como artefacto durante 90 días.

## Costos estimados (Infracost)

Infracost estima el costo mensual de cada ambiente leyendo el código y su `tfvars`, sin desplegar
nada. Se ejecuta en cada pull request y el reporte completo se descarga como artefacto
`reporte-infracost`.

| Ambiente | Costo mensual estimado |
|---|---|
| dev | USD 102.89 |
| qa | USD 223.11 |
| prod | USD 339.08 |
| **Total** | **USD 665.07** |

Reporte del 12 de diciembre de 2026. Los costos que dependen del uso no están incluidos.

## Convenciones

- Commits con [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/):
  `feat(network): crear la VPC`, `fix(waf): ...`, `ci(dev): ...`, `docs: ...`.
- Nada se sube sin pull request y sin revisión.

## Antes de abrir un pull request

```bash
terraform fmt -recursive iac
terraform -chdir=iac/envs/dev init -backend=false
terraform -chdir=iac/envs/dev validate
docker run --rm --volume "${PWD}:/repo" --workdir /repo bridgecrew/checkov --directory iac --config-file .checkov.yaml
```

## Checkov

Las excepciones se documentan en el recurso con `#checkov:skip=CKV_...:motivo`. El reporte de cada
pull request se descarga como artefacto `reporte-checkov` desde la ejecución del workflow.