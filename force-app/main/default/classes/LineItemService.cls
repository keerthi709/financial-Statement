public with sharing class LineItemService {
    @AuraEnabled(cacheable=true)
    public static List<Financial_Line_Item__c> getLineItems(Id statementId) {
        return [
            SELECT Id, Account_Name__c, Current_Year_Amount__c, Prior_Year_Amount__c, Variance__c
            FROM Financial_Line_Item__c
            WHERE Financial_Statement__c = :statementId
            ORDER BY Account_Name__c
        ];
    }
}
