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
 * -Dusers=N                new users per second (max mode: added at every step)
 * -Dfrom=N                 max mode only: warm up for 30 seconds, then start the steps at N
 * -DbaseUrl=http://...     server to test
 */
public class HitSimulation extends Simulation {

  private static final String MODE = System.getProperty("mode", "load");
  private static final int USERS = Integer.getInteger("users", 10);
  private static final int FROM = Integer.getInteger("from", 0);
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

  private OpenInjectionStep[] profile() {
    switch (MODE) {
      case "smoke": // one user, to see that the script works
        return new OpenInjectionStep[] {atOnceUsers(1)};
      case "max": // staircase: 10 steps of 20 seconds, USERS more at every step
        if (FROM > 0) {
          return new OpenInjectionStep[] {
            rampUsersPerSec(1).to(FROM).during(Duration.ofSeconds(30)),
            incrementUsersPerSec(USERS).times(10).eachLevelLasting(Duration.ofSeconds(20)).startingFrom(FROM)
          };
        }
        return new OpenInjectionStep[] {
          incrementUsersPerSec(USERS).times(10).eachLevelLasting(Duration.ofSeconds(20)).startingFrom(USERS)
        };
      case "stress": // 3 minutes: keeps climbing up to USERS and stays there
        return new OpenInjectionStep[] {
          rampUsersPerSec(1).to(USERS).during(Duration.ofSeconds(120)),
          constantUsersPerSec(USERS).during(Duration.ofSeconds(60))
        };
      case "load": // 3 minutes: short warm-up, then a steady load
        return new OpenInjectionStep[] {
          rampUsersPerSec(1).to(USERS).during(Duration.ofSeconds(30)),
          constantUsersPerSec(USERS).during(Duration.ofSeconds(150))
        };
      default:
        throw new IllegalArgumentException("Unknown mode: " + MODE);
    }
  }

  {
    setUp(scn.injectOpen(profile())).protocols(httpProtocol);
  }
}
