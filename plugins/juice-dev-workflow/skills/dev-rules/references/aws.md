# AWS 구성

## 기본 구성 (서울 리전 ap-northeast-2)
```
사용자 → CloudFront ─┬─ (B2B) S3 정적 호스팅: React 빌드
                     └─ (B2C) Amplify Hosting: Next.js
       → ALB → ECS Fargate: FastAPI 컨테이너 (ECR 이미지)
                 ├─ RDS PostgreSQL (프라이빗 서브넷)
                 ├─ ElastiCache Redis (필요 시)
                 └─ S3 (업로드 파일, 비공개)
비밀값: Secrets Manager · 로그: CloudWatch · 도메인: Route 53 · 인증서: ACM
```

## 규칙
- dev / prod 환경을 분리한다(별도 DB, 별도 버킷).
- RDS·Redis는 프라이빗 서브넷, 외부 직접 접속 금지.
- RDS 자동 백업 켜기(보존 7일 이상).
- IAM은 최소 권한: ECS 작업 역할은 해당 버킷·시크릿에만 접근.
- 가능하면 인프라는 코드로 관리(AWS CDK 또는 Terraform)하되, 처음 도입 시 사용자에게 확인.

## 비용 주의 (리소스 생성 전 사용자에게 알리고 승인받기)
- 상시 과금: RDS, ECS Fargate 작업, ALB, NAT Gateway, ElastiCache
- dev 환경은 작은 사양, 사용하지 않는 시간 중지 검토
- AWS 리소스 생성·삭제·결제와 관련된 작업은 자동으로 하지 않고 담당자 승인을 받는다.
