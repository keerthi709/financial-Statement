public with sharing class ReviewController {
    
    @AuraEnabled(cacheable=true)
    public static List<Review__c> getReviews(Id statementId) {
        return [
            SELECT Id, Name, Comment__c, Status__c, Severity__c 
            FROM Review__c 
            WHERE Financial_Statement__c = :statementId
        ];
    }

    @AuraEnabled
    public static void updateReviewStatus(Id reviewId, String newStatus) {
        Review__c rev = [SELECT Id, Status__c FROM Review__c WHERE Id = :reviewId LIMIT 1];
        rev.Status__c = newStatus;
        update rev;
    }
}
