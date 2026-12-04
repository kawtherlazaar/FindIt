package tn.findit.soap;
import jakarta.jws.*;
@WebService(name="MatchingService",targetNamespace="http://soap.findit.tn/")
public class MatchingService {
 @WebMethod(operationName="calculateMatchScore")
 public int calculateMatchScore(String categorySame,int commonKeywordCount,String areaSame,long daysDifference){
  int score=0;if(Boolean.parseBoolean(categorySame))score+=40;
  if(commonKeywordCount>0)score+=Math.min(30,commonKeywordCount*10);
  if(Boolean.parseBoolean(areaSame))score+=20;
  if(daysDifference<=3)score+=10;else if(daysDifference<=7)score+=5;
  return Math.min(score,100);
 }
 @WebMethod(operationName="explainMatch")
 public String explainMatch(String categorySame,int commonKeywordCount,String areaSame,long daysDifference){
  StringBuilder b=new StringBuilder();
  if(Boolean.parseBoolean(categorySame))b.append("Même catégorie; ");
  if(commonKeywordCount>0)b.append(commonKeywordCount).append(" mot(s)-clé(s) commun(s); ");
  if(Boolean.parseBoolean(areaSame))b.append("Même zone approximative; ");
  if(daysDifference<=7)b.append("Dates proches; ");
  if(b.length()==0)b.append("Aucun critère significatif commun.");
  return b.toString();
 }
}
