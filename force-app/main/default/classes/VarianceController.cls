public with sharing class VarianceController {
    @AuraEnabled(cacheable=true)
    public static List<VarianceWrapper> getVarianceData(Id statementId) {
        List<Financial_Line_Item__c> items = [
            SELECT Id, GL_Code__c, Account_Name__c, Current_Year_Amount__c, 
                   Prior_Year_Amount__c, Category__c
            FROM Financial_Line_Item__c
            WHERE Financial_Statement__c = :statementId
        ];

        List<VarianceWrapper> results = new List<VarianceWrapper>();
        for (Financial_Line_Item__c li : items) {
            Decimal cur = li.Current_Year_Amount__c == null ? 0 : li.Current_Year_Amount__c;
            Decimal pri = li.Prior_Year_Amount__c == null ? 0 : li.Prior_Year_Amount__c;
            Decimal variance = pri != 0 ? ((cur - pri) / pri) : 0;

            results.add(new VarianceWrapper(
                li.GL_Code__c,
                li.Account_Name__c,
                cur,
                pri,
                variance,
                li.Category__c
            ));
        }
        return results;
    }

    public class VarianceWrapper {
        @AuraEnabled public String GLCode { get; set; }
        @AuraEnabled public String AccountName { get; set; }
        @AuraEnabled public Decimal CurrentYear { get; set; }
        @AuraEnabled public Decimal PriorYear { get; set; }
        @AuraEnabled public Decimal VariancePercent { get; set; }
        @AuraEnabled public String Category { get; set; }

        public VarianceWrapper(String gl, String acc, Decimal cur, Decimal pri, Decimal var, String cat) {
            GLCode = gl;
            AccountName = acc;
            CurrentYear = cur;
            PriorYear = pri;
            VariancePercent = var;
            Category = cat;
        }
    }
}
