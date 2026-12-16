cd ~
curl https://start.spring.io/starter.zip \
  -d type=maven-project \
  -d packaging=jar \
  -d bootVersion=4.0.1 \
  -d dependencies=web,cloud-gcp \
  -d javaVersion=21 \
  -d name=HelloSecretManager \
  -d artifactId=HelloSecretManager \
  -o ~/hello-secret-manager.zip \
  && unzip -o -d hello-secret-manager ~/hello-secret-manager.zip \
  && cd hello-secret-manager

cat > ~/hello-secret-manager/src/main/java/com/example/HelloSecretManager/HelloSecretManagerController.java <<EOF
package com.example.HelloSecretManager;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloSecretManagerController {
    String greeting = "Hi";

    @GetMapping("/")
    public String hello() {
        return greeting + " World!";
    }
}

EOF

cd ~/hello-secret-manager
./mvnw -DskipTests spring-boot:run | tee verify_response.txt