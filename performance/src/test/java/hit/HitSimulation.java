package hit;

import static io.gatling.javaapi.core.CoreDsl.*;
import static io.gatling.javaapi.http.HttpDsl.*;

import io.gatling.javaapi.core.*;
import io.gatling.javaapi.http.*;
import java.time.Duration;

/**
 * Same scenario as hit-devops.har:
 * open page -> submit a valid form -> Reset -> submit an empty form -> open About.
 *
 * -Dmode=smoke|max|load|stress   which test to run
 * -Dusers=N                users on the site at the same time (max mode: added at every step)
 * -Dfrom=N                 max mode only: number of users in the first step
 * -DbaseUrl=http://...     server to test
 */
public class HitSimulation extends Simulation {

  private static final String MODE = System.getProperty("mode", "load");
  private static final int USERS = Integer.getInteger("users", 10);
  private static final int FROM = Integer.getInteger("from", USERS);
  private static final String BASE_URL = System.getProperty("baseUrl", "http://74.148.50.180:8080");
  private static final String PAGE = "/rondanieldolevlior/index.jsp";

  private final HttpProtocolBuilder httpProtocol =
      http.baseUrl(BASE_URL).acceptHeader("text/html").userAgentHeader("Gatling HIT DevOps Project");

  private final ScenarioBuilder scn =
      scenario("HIT user - " + MODE)
          .exec(http("1 Open page").get(PAGE)
              .check(status().is(200), substring("HIT DevOps Project")))
          .pause(1)
          .exec(http("2 Valid form").get(PAGE)
              .queryParam("submitted", "1")
              .queryParam("name", "Dana")
              .queryParam("email", "dana@example.com")
              .queryParam("age", "25")
              .queryParam("terms", "1")
              .check(status().is(200), substring("Hello, Dana!")))
          .pause(1)
          .exec(http("3 Reset").get(PAGE)
              .check(status().is(200), substring("HIT DevOps Project")))
          .pause(1)
          .exec(http("4 Empty form").get(PAGE)
              .queryParam("submitted", "1")
              .queryParam("name", "")
              .queryParam("email", "")
              .queryParam("age", "")
              .check(status().is(200), substring("Error: please fix 3 issues below.")))
          .pause(1)
          .exec(http("5 About").get(PAGE)
              .queryParam("about", "1")
              .check(status().is(200), substring("id=\"aboutText\"")));

  // Closed model: when a user finishes, a new one takes the place,
  // so the number of users on the site at the same time is exactly what we set.
  private ClosedInjectionStep[] profile() {
    switch (MODE) {
      case "smoke": // one user, to see that the script works
        return new ClosedInjectionStep[] {constantConcurrentUsers(1).during(Duration.ofSeconds(3))};
      case "max": // staircase: 30 seconds of warm-up, then 10 steps of 20 seconds
        return new ClosedInjectionStep[] {
          rampConcurrentUsers(1).to(FROM).during(Duration.ofSeconds(30)),
          incrementConcurrentUsers(USERS).times(10).eachLevelLasting(Duration.ofSeconds(20)).startingFrom(FROM)
        };
      case "stress": // 3 minutes: keeps climbing up to USERS and stays there
        return new ClosedInjectionStep[] {
          rampConcurrentUsers(1).to(USERS).during(Duration.ofSeconds(120)),
          constantConcurrentUsers(USERS).during(Duration.ofSeconds(60))
        };
      case "load": // 3 minutes: short warm-up, then a steady load
        return new ClosedInjectionStep[] {
          rampConcurrentUsers(1).to(USERS).during(Duration.ofSeconds(30)),
          constantConcurrentUsers(USERS).during(Duration.ofSeconds(150))
        };
      default:
        throw new IllegalArgumentException("Unknown mode: " + MODE);
    }
  }

  {
    setUp(scn.injectClosed(profile())).protocols(httpProtocol);
  }
}
