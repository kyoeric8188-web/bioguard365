# BioGuard 365 V3.1 Free Edition
V3.0 기반. 기존 지도, 파일 조회, 자가진단, 보고서, 관리자, AI 상담 유지. AI 서버를 Gemini REST generateContent로 교체.

1. ZIP을 풀고 내부 파일을 기존 GitHub 저장소 루트에 업로드. index.html 및 api/assistant.js 교체 필수. 기존 api/diseases.js 및 official-extract.csv 유지.
2. https://aistudio.google.com/apikey 에서 무료 프로젝트 API 키 발급. 결제 계정 연결이나 유료 업그레이드는 하지 말 것. https://aistudio.google.com/rate-limit 에서 모델과 실제 무료 한도를 확인.
3. Vercel Production 환경변수 GEMINI_API_KEY, BIOGUARD_ACCESS_CODE(12자 이상 무작위 비밀) 등록. GEMINI_MODEL 선택 변수(기본 gemini-3.1-flash-lite; 허용 모델 gemini-3.5-flash-lite, gemini-2.5-flash-lite도 가능 여부 확인 후 선택). 이전 OPENAI_API_KEY는 사용하지 않음.
4. 최신 커밋 Redeploy. 사이트에서 가상 농가 자가진단 및 AI 보고서/상담 테스트.

무료는 Google 프로젝트가 Free Tier 상태일 때 해당 한도 내에서만 적용. 앱은 유료 전환을 하지 않지만 결제 연결된 프로젝트의 과금을 판별하거나 차단하지 못함. 429 응답 시 재시도 자동 반복 없음. 기존 규칙 안내 이용 가능. API 키 및 접근코드를 GitHub나 채팅에 공개하지 말 것. 무료 서비스 입력과 출력이 Google 제품 개선에 사용될 수 있으므로 가상 진단과 공개 자료만 사용. 공유 접근코드는 시연용이며 영구적 분산 호출 제한이나 사용자 인증이 아님. 공식 자료 요약 기반이며 실시간 RAG 또는 전체 발생 현황 아님. Vercel Hobby는 개인 비상업적 시제품 용도로 제한될 수 있으므로 기관 운영은 별도 검토.
공식 문서: https://ai.google.dev/gemini-api/docs/pricing ; https://ai.google.dev/gemini-api/docs/rate-limits
