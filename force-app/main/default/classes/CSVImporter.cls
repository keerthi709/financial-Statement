public with sharing class CSVImporter {
    @AuraEnabled
    public static void importLineItems(String csvContent, Id statementId) {
        if (String.isBlank(csvContent) || statementId == null) {
            throw new AuraHandledException('CSV content or Statement Id is missing.');
        }

        //  Step 1: Delete existing line items for this statement
        List<Financial_Line_Item__c> oldItems = [
            SELECT Id 
            FROM Financial_Line_Item__c
            WHERE Financial_Statement__c = :statementId
        ];
        if (!oldItems.isEmpty()) {
            delete oldItems;
        }

        // Step 2: Parse CSV
        List<Financial_Line_Item__c> newItems = new List<Financial_Line_Item__c>();
        List<String> rows = csvContent.split('\n');
        if (rows.size() <= 1) {
            throw new AuraHandledException('CSV has no data rows.');
        }

        // Get headers
        List<String> headers = rows[0].split(',');
        Map<String, Integer> headerIndex = new Map<String, Integer>();
        for (Integer i = 0; i < headers.size(); i++) {
            headerIndex.put(headers[i].trim().toLowerCase(), i);
        }

        //  Step 3: Create new line items
        for (Integer r = 1; r < rows.size(); r++) {
            if (String.isBlank(rows[r])) continue;

            List<String> cols = rows[r].split(',');

            Financial_Line_Item__c li = new Financial_Line_Item__c();
            li.Financial_Statement__c = statementId;

            if (headerIndex.containsKey('gl code'))
                li.GL_Code__c = cols[headerIndex.get('gl code')].trim();

            if (headerIndex.containsKey('account name'))
                li.Account_Name__c = cols[headerIndex.get('account name')].trim();

            if (headerIndex.containsKey('current year amount'))
                li.Current_Year_Amount__c = Decimal.valueOf(cols[headerIndex.get('current year amount')]);

            if (headerIndex.containsKey('prior year amount'))
                li.Prior_Year_Amount__c = Decimal.valueOf(cols[headerIndex.get('prior year amount')]);

            if (headerIndex.containsKey('category'))
                li.Category__c = cols[headerIndex.get('category')].trim();

            newItems.add(li);
        }

        //  Step 4: Insert new records
        if (!newItems.isEmpty()) {
            insert newItems;
        }
    }
}
