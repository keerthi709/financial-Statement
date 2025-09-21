public with sharing class WorkpaperService {

    @AuraEnabled
    public static Id generateWP514(Id statementId) {
        // Fetch financial line items
        List<Financial_Line_Item__c> lineItems = [
            SELECT Id, Account_Name__c, Current_Year_Amount__c, Prior_Year_Amount__c, Category__c
            FROM Financial_Line_Item__c
            WHERE Financial_Statement__c = :statementId
        ];

        if (lineItems.isEmpty()) {
            throw new AuraHandledException('No Financial Line Items found for this statement.');
        }

        // Fetch reviews with latest status
        List<Review__c> reviews = [
            SELECT Id, Comment__c, Status__c, Severity__c, Reviewer__c, Reviewer__r.Name
            FROM Review__c
            WHERE Financial_Statement__c = :statementId
            ORDER BY CreatedDate ASC
        ];

        // HTML + CSS styles
        String html = '<html><head><style>' +
            'table {width:100%; border-collapse:collapse; font-family:Arial; font-size:13px;}' +
            'th, td {border:1px solid #ddd; padding:8px; text-align:center;}' +
            'th {background-color:#4CAF50; color:white;}' +
            'tr:nth-child(even) {background-color:#f9f9f9;}' +
            '.red {color:red; font-weight:bold;}' +
            '.green {color:green; font-weight:bold;}' +
            '.orange {color:orange; font-weight:bold;}' +
            '</style></head><body>';

        html += '<h1>WP-514 — Sales Reconciliation</h1>';
        html += '<p><b>Statement:</b> ' + statementId + '</p>';

        // Variance Table
        html += '<table><tr>' +
            '<th>Account</th><th>Current Year</th><th>Prior Year</th><th>Variance %</th>' +
            '</tr>';

        Set<String> processed = new Set<String>();

        for (Financial_Line_Item__c item : lineItems) {
            if (processed.contains(item.Account_Name__c)) continue;
            processed.add(item.Account_Name__c);

            Decimal cur = (item.Current_Year_Amount__c == null) ? 0 : item.Current_Year_Amount__c;
            Decimal pri = (item.Prior_Year_Amount__c == null) ? 0 : item.Prior_Year_Amount__c;

            String varianceStr = '0.00%';
            String cssClass = '';

            if (pri != 0) {
                Decimal variance = ((cur - pri) / pri) * 100;
                Decimal rounded = variance.setScale(2, RoundingMode.HALF_UP);
                varianceStr = String.valueOf(rounded) + '%';

                // Business Rules: color logic
                String category = (item.Category__c != null) ? item.Category__c.trim().toLowerCase() : '';

                if (category == 'sales') {
                    cssClass = (cur >= pri) ? 'green' : 'red';
                } else if (category == 'cogs' || category == 'expenses') {
                    cssClass = (cur > pri) ? 'red' : 'green';
                } else if (category == 'assets') {
                    cssClass = (cur >= pri) ? 'green' : 'red';
                } else if (category == 'liabilities') {
                    cssClass = (cur > pri) ? 'red' : 'green';
                } else {
                    cssClass = (variance >= 0) ? 'red' : 'green'; // fallback
                }
            }

            html += '<tr>' +
                '<td>' + item.Account_Name__c + '</td>' +
                '<td>' + formatCurrency(cur) + '</td>' +
                '<td>' + formatCurrency(pri) + '</td>' +
                '<td class="' + cssClass + '">' + varianceStr + '</td>' +
                '</tr>';
        }
        html += '</table>';

        // Review Findings
        html += '<h2>Review Findings</h2>';
        if (reviews.isEmpty()) {
            html += '<p>No findings added yet.</p>';
        } else {
            html += '<table><tr>' +
                '<th>Comment</th><th>Status</th><th>Severity</th>' +
                '</tr>';

            for (Review__c r : reviews) {
                String sevClass = '';
                if (r.Severity__c != null) {
                    if (r.Severity__c.toLowerCase() == 'high') {
                        sevClass = 'red';
                    } else if (r.Severity__c.toLowerCase() == 'medium') {
                        sevClass = 'orange';
                    } else if (r.Severity__c.toLowerCase() == 'low') {
                        sevClass = 'green';
                    }
                }

                html += '<tr>' +
                    '<td>' + (r.Comment__c == null ? '' : r.Comment__c) + '</td>' +
                    '<td>' + (r.Status__c == null ? '' : r.Status__c) + '</td>' +
                    '<td class="' + sevClass + '">' + (r.Severity__c == null ? '' : r.Severity__c) + '</td>' +
                    '</tr>';
            }
            html += '</table>';
        }

        html += '</body></html>';

        // Save file in Salesforce
        ContentVersion cv = new ContentVersion(
            Title = 'WP-514_' + statementId,
            PathOnClient = 'WP-514_' + statementId + '.html',
            VersionData = Blob.valueOf(html)
        );
        insert cv;

        Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        // Create Workpaper record
        Workpaper__c wp = new Workpaper__c(
            Linked_Statement__c = statementId,
            Generated_File_ID__c = contentDocId,
            Status__c = 'Generated',
            Summary__c = 'WP-514 generated successfully for Financial Statement ' + statementId
        );
        insert wp;

        return wp.Id;
    }

    // Currency formatting helper (Indian style ₹12,34,567.00)
    private static String formatCurrency(Decimal value) {
        if (value == null) return '₹0.00';
        return '₹' + value.setScale(2, RoundingMode.HALF_UP).format();
    }
}
