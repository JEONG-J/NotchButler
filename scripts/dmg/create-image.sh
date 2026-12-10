#!/bin/bash
# create-image.sh — `diskutil image create from` 을 최대 3번 시도한다. 인자는 그대로 넘긴다.
# CI 러너에서 `newfs_apfs` 가 간헐적으로 실패해(error 153/154) 같은 명령을 다시 하면 통과한다.
#
# 사용법: scripts/dmg/create-image.sh <diskutil image create from 인자…> <대상 이미지>
#
# 작성자 제옹(euijjang97)

set -u

# 인자가 없으면 아래 `${!#}` 가 이 스크립트 자신을 가리켜 지워진다.
: "${1:?사용법: create-image.sh <diskutil image create from 인자…> <대상 이미지>}"

for attempt in 1 2 3; do
    diskutil image create from "$@" && exit 0
    status=$?
    [ "$attempt" -lt 3 ] || break
    echo "경고: DMG 이미지 생성 실패($attempt/3, 종료 코드 $status), 다시 시도합니다." >&2
    rm -f "${!#}"
    sleep 3
done
exit "$status"
