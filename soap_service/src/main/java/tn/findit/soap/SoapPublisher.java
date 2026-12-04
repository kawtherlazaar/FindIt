package tn.findit.soap;
import jakarta.xml.ws.Endpoint;
public class SoapPublisher {
 public static void main(String[] args){
  String url="http://0.0.0.0:8090/ws/matching";
  Endpoint.publish(url,new MatchingService());
  System.out.println("FindIt JAX-WS publié : http://localhost:8090/ws/matching?wsdl");
 }
}
