import "@typespec/http";
import "@typespec/openapi";

import "../../common/auth.tsp";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace BomBomAPI;

@doc("증감 방향")
enum ChangeDirection {
  UP,
  DOWN,
  SAME,
}

@doc("월간 리포트 조회 조건")
model MonthlyReportRequest {
  @doc("조회할 연도")
  @minValue(1)
  @extension("x-message", "year는 1 이상의 값이어야 합니다.")
  year: int32;

  @doc("조회할 월 (1-12)")
  @minValue(1)
  @maxValue(12)
  @extension("x-message", "month는 1 이상 12 이하의 값이어야 합니다.")
  month: int32;
}

@doc("월간 리포트 대시보드 조회 조건")
model MonthlyReportDashboardRequest {
  ...MonthlyReportRequest;

  @doc("자주 읽은 뉴스레터 조회 개수")
  @minValue(1)
  @extension("x-message", "limit는 1 이상의 값이어야 합니다.")
  limit: int32;

  @doc("뉴스레터 이름을 표시할 언어. 영어 이름이 없으면 원래 이름을 반환합니다.")
  language?: "ko" | "en" = "ko";
}

alias MonthlyReportQuery = {
  @doc("조회할 연도")
  @query
  @minValue(1)
  @extension("x-message", "year는 1 이상의 값이어야 합니다.")
  year: int32;

  @doc("조회할 월 (1-12)")
  @query
  @minValue(1)
  @maxValue(12)
  @extension("x-message", "month는 1 이상 12 이하의 값이어야 합니다.")
  month: int32;
};

alias MonthlyReportDashboardQuery = {
  ...MonthlyReportQuery;

  @doc("자주 읽은 뉴스레터 조회 개수")
  @query
  @minValue(1)
  @extension("x-message", "limit는 1 이상의 값이어야 합니다.")
  limit: int32;

  @doc("뉴스레터 이름을 표시할 언어. 영어 이름이 없으면 원래 이름을 반환합니다.")
  @query
  language?: "ko" | "en" = "ko";
};

@doc("읽기 캘린더의 하루 정보")
model ReadingCalendarDayResponse {
  @doc("날짜 (yyyy-MM-dd)")
  date: plainDate;

  @doc("해당 날짜에 아티클을 읽었는지 여부")
  read: boolean;

  @doc("해당 날짜에 읽은 아티클 수")
  @extension("x-java-primitive", true)
  readCount: int64;
}

@doc("자주 읽은 뉴스레터 정보")
model FrequentReadNewsletterResponse {
  @doc("순위 (1-base)")
  rank: int32;

  @doc("뉴스레터 ID")
  newsletterId: int64;

  @doc("뉴스레터명")
  name: string;

  @doc("이번 달 읽은 아티클 수")
  @extension("x-java-primitive", true)
  readCount: int64;
}

@doc("월간 읽기 대시보드 응답")
model ReadingDashboardResponse {
  @doc("이번 달 읽은 아티클 수")
  @extension("x-java-primitive", true)
  readArticleCount: int64;

  @doc("지난 달 대비 읽은 아티클 수 증감률 (%)")
  readArticleChangeRate: float64 | null;

  readArticleChangeDirection: ChangeDirection | null;

  @doc("북마크 개수")
  @extension("x-java-primitive", true)
  bookmarkCount: int64;

  @doc("자주 읽은 뉴스레터 TOP")
  frequentReadNewsletters: FrequentReadNewsletterResponse[];
}

@doc("읽기 캘린더 조회 성공")
model GetReadingCalendarOk {
  @statusCode statusCode: 200;
  @body body: ReadingCalendarDayResponse[];
}

@doc("잘못된 연·월 파라미터 요청")
model GetReadingCalendarBadRequest {
  @statusCode statusCode: 400;
}

@doc("인증 실패")
model GetReadingCalendarUnauthorized {
  @statusCode statusCode: 401;
}

@doc("읽기 대시보드 조회 성공")
model GetReadingDashboardOk {
  @statusCode statusCode: 200;
  @body body: ReadingDashboardResponse;
}

@doc("잘못된 연·월, 조회 개수 또는 언어")
model GetReadingDashboardBadRequest {
  @statusCode statusCode: 400;
}

@doc("인증 실패")
model GetReadingDashboardUnauthorized {
  @statusCode statusCode: 401;
}

@tag("MonthlyReport")
@route("/api/v1/members/me/reading")
namespace Reading {
  @summary("월간 읽기 캘린더 조회")
  @doc("로그인한 회원의 해당 연·월 일자별 읽기 현황을 조회합니다.")
  @operationId("getReadingCalendar")
  @useAuth(sessionCookie)
  @extension("x-needs-login-member", true)
  @extension("x-spring-query-model", "MonthlyReportRequest")
  @get
  @route("/calendar")
  op getReadingCalendar(
    ...MonthlyReportQuery,
  ): GetReadingCalendarOk | GetReadingCalendarBadRequest | GetReadingCalendarUnauthorized;

  @summary("월간 읽기 대시보드 조회")
  @doc("""
    로그인한 회원의 해당 연·월 읽기 통계를 조회합니다.
    읽은 아티클 수(지난 달 대비 증감 포함), 북마크 수, 자주 읽은 뉴스레터를 반환합니다.
    """)
  @operationId("getReadingDashboard")
  @useAuth(sessionCookie)
  @extension("x-needs-login-member", true)
  @extension("x-spring-query-model", "MonthlyReportDashboardRequest")
  @get
  @route("/dashboard")
  op getReadingDashboard(
    ...MonthlyReportDashboardQuery,
  ): GetReadingDashboardOk | GetReadingDashboardBadRequest | GetReadingDashboardUnauthorized;
}
