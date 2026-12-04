
package tn.findit.config;

import java.io.IOException;
import java.util.List;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.stereotype.Component;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.filter.OncePerRequestFilter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import tn.findit.security.JwtService;

@Configuration
public class SecurityConfig {

 @Bean
 SecurityFilterChain chain(HttpSecurity http, JwtFilter filter) throws Exception {
  return http
          .csrf(c -> c.disable())
          .cors(c -> {})
          .sessionManagement(s ->
                  s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
          .authorizeHttpRequests(a -> a
                  .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                  .requestMatchers(
                          "/api/auth/**",
                          "/uploads/**",
                          "/swagger-ui/**",
                          "/swagger-ui.html",
                          "/v3/api-docs/**"
                  ).permitAll()
                  .anyRequest().authenticated()
          )
          .addFilterBefore(filter, UsernamePasswordAuthenticationFilter.class)
          .build();
 }

 @Bean
 BCryptPasswordEncoder passwordEncoder() {
  return new BCryptPasswordEncoder();
 }

 @Bean
 UrlBasedCorsConfigurationSource corsConfigurationSource() {
  CorsConfiguration config = new CorsConfiguration();

  config.setAllowedOriginPatterns(List.of(
          "http://localhost:*",
          "http://127.0.0.1:*"
  ));

  config.setAllowedMethods(List.of(
          "GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"
  ));

  config.setAllowedHeaders(List.of("*"));
  config.setAllowCredentials(false);

  UrlBasedCorsConfigurationSource source =
          new UrlBasedCorsConfigurationSource();

  source.registerCorsConfiguration("/**", config);

  return source;
 }
}

@Component
class JwtFilter extends OncePerRequestFilter {

 private final JwtService jwt;

 JwtFilter(JwtService jwt) {
  this.jwt = jwt;
 }

 @Override
 protected void doFilterInternal(
         HttpServletRequest req,
         HttpServletResponse res,
         FilterChain chain
 ) throws ServletException, IOException {

  String h = req.getHeader(HttpHeaders.AUTHORIZATION);

  if (h != null && h.startsWith("Bearer ")) {
   try {
    String email = jwt.subject(h.substring(7));

    SecurityContextHolder.getContext().setAuthentication(
            new UsernamePasswordAuthenticationToken(
                    email, null, List.of()
            )
    );

   } catch (Exception e) {
    res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
    return;
   }
  }

  chain.doFilter(req, res);
 }
}
