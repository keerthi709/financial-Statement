public with sharing class WorkpaperController {

    // Get financial line items with variance
    @AuraEnabled(cacheable=true)
    public static List<LineItemWrapper> getLineItems(Id statementId) {
        List<LineItemWrapper> results = new List<LineItemWrapper>();

        List<Financial_Line_Item__c> items = [
            SELECT Id, GL_Code__c, Account_Name__c, Current_Year_Amount__c, 
                   Prior_Year_Amount__c, Category__c
            FROM Financial_Line_Item__c
            WHERE Financial_Statement__c = :statementId
            ORDER BY Account_Name__c NULLS LAST
        ];

        for (Financial_Line_Item__c li : items) {
            Decimal cur = (li.Current_Year_Amount__c == null) ? 0 : li.Current_Year_Amount__c;
            Decimal pri = (li.Prior_Year_Amount__c == null) ? 0 : li.Prior_Year_Amount__c;
            Decimal varianceDecimal;
            String varianceFormatted;
            String varianceColor;

            if (pri == 0) {
                varianceDecimal = null;
                varianceFormatted = (cur == 0) ? '0.00%' : '—';
                varianceColor = 'black';
            } else {
                varianceDecimal = (cur - pri) / pri;
                Decimal pct = (varianceDecimal * 100).setScale(2, RoundingMode.HALF_UP);
                varianceFormatted = String.valueOf(pct) + '%';

                // ✅ Apply formula logic for colors
                String category = li.Category__c != null ? li.Category__c.toLowerCase() : '';

                if (category == 'sales' || category == 'revenue') {
                    varianceColor = (varianceDecimal >= 0) ? 'red' : 'green';
                } else if (category == 'cogs' || category == 'expenses' || category == 'liabilities') {
                    varianceColor = (varianceDecimal >= 0) ? 'red' : 'green';
                } else { 
                    varianceColor = (varianceDecimal >= 0) ? 'green' : 'red'; // default for assets
                }
            }

            results.add(new LineItemWrapper(
                li.Id, li.GL_Code__c, li.Account_Name__c, cur, pri, varianceFormatted, varianceColor, li.Category__c
            ));
        }

        return results;
    }

    // Get review findings
    @AuraEnabled(cacheable=true)
    public static List<Review__c> getReviews(Id statementId) {
        return [
            SELECT Id, Name, Comment__c, Status__c, Severity__c, Reviewer__c
            FROM Review__c
            WHERE Financial_Statement__c = :statementId
            ORDER BY CreatedDate
        ];
    }

    // Wrapper class
    public class LineItemWrapper {
        @AuraEnabled public Id Id { get; set; }
        @AuraEnabled public String GLCode { get; set; }
        @AuraEnabled public String AccountName { get; set; }
        @AuraEnabled public Decimal CurrentYear { get; set; }
        @AuraEnabled public Decimal PriorYear { get; set; }
        @AuraEnabled public String VarianceFormatted { get; set; }
        @AuraEnabled public String VarianceColor { get; set; }
        @AuraEnabled public String Category { get; set; }

        public LineItemWrapper(Id id, String gl, String acc, Decimal cur, Decimal pri, String varFmt, String varColor, String cat) {
            this.Id = id;
            this.GLCode = gl;
            this.AccountName = acc;
            this.CurrentYear = cur;
            this.PriorYear = pri;
            this.VarianceFormatted = varFmt;
            this.VarianceColor = varColor;
            this.Category = cat;
        }
    }
}
