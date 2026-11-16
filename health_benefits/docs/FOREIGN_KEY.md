# 의료 혜택의 원본 참조

`public.healty_benefit.id`는 `public.benefit.id`를 참조하는 공유 기본키입니다.
원본 혜택 1건에 의료 혜택은 0~1건이며, 의료 혜택에는 원본이 반드시 존재해야 합니다.
제약조건 이름은 `healty_benefit_benefit_id_fkey`입니다.

- ON DELETE RESTRICT / ON UPDATE RESTRICT: 참조 중인 원본의 삭제와 ID 변경을 제한합니다.
- 조회 컬럼, 기존 행, identity 설정은 변경하지 않습니다.
- FK는 원본 존재만 보장합니다. 복사된 설명/신청 기간이나 source/service ID의 동일성을 자동 동기화하지 않습니다.
- 새 의료 혜택은 원본에서 선별해 원본 ID를 명시적으로 복사하세요. 생성 스크립트는 기존과 같이 OVERRIDING SYSTEM VALUE를 사용합니다. 별도 identity로 새 ID를 발급해 넣는 용도로 쓰지 마세요.
- 의료 혜택 행 자체는 삭제할 수 있으며 이때 원본은 유지됩니다.

## 기존 DB에 적용

먼저 두 테이블의 행과 스키마를 백업합니다.
`database/sql/add_healty_benefit_fk.sql`을 한 번에 실행합니다.
원본 누락이나 ID 기준 source/source_service_id 불일치가 있으면 중단하며 데이터를 자동 수정하지 않습니다.
검사와 추가는 한 트랜잭션에서 수행합니다. 잠금 대기 한도는 5초입니다.
같은 정의의 제약조건이 이미 있으면 검증 후 유지합니다.
`preprocessing/create_healty_benefit.py`도 생성 시 동일한 FK를 추가합니다.

## 되돌리기

`database/sql/rollback_healty_benefit_fk.sql`은 이 FK만 제거합니다. 행과 컬럼은 삭제하지 않습니다.

## 운영 DB 스키마 확인

2026-11-16 조회 기준 benefit은 18컬럼, healty_benefit은 22컬럼입니다.
기존 문서의 19컬럼 외에 application_method(text), application_forms(jsonb), legal_basis(배열)가 존재합니다.
이 3개는 이번 FK 변경으로 추가한 컬럼이 아닙니다.
