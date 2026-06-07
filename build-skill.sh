#!/usr/bin/env bash
# llm-wiki 스킬을 Cowork 설치용 .skill 패키지로 묶는다.
# 사용법: ./build-skill.sh   → dist/llm-wiki.skill 생성
set -euo pipefail
cd "$(dirname "$0")"

SKILL_NAME="llm-wiki"
SRC="skill"               # SKILL.md / references/ 가 있는 원본 폴더
OUT="dist/${SKILL_NAME}.skill"

# zip 내부 최상위 폴더명은 반드시 스킬명이어야 한다 → staging에 복사
rm -rf ".build/${SKILL_NAME}" "${OUT}"
mkdir -p ".build/${SKILL_NAME}" "dist"
cp "${SRC}/SKILL.md" ".build/${SKILL_NAME}/SKILL.md"
[ -d "${SRC}/references" ] && cp -R "${SRC}/references" ".build/${SKILL_NAME}/references"
[ -d "${SRC}/assets" ]     && cp -R "${SRC}/assets"     ".build/${SKILL_NAME}/assets"

# store 방식(-0), 확장속성 제외(-X), macOS 잡파일 제외
( cd .build && zip -r -0 -X "../${OUT}" "${SKILL_NAME}" -x "*.DS_Store" "*/__MACOSX/*" >/dev/null )
rm -rf .build

echo "생성됨: ${OUT}"
unzip -l "${OUT}"
