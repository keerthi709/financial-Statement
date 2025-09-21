trigger FinancialStatementTrigger on Financial_Statement__c (after insert) {
    List<Review__c> reviewsToInsert = new List<Review__c>();

    for (Financial_Statement__c fs : Trigger.new) {
        // Auto-generate default review findings
        reviewsToInsert.add(new Review__c(
            Name = 'R-001',
            Comment__c = 'Check sales revenue variance',
            Status__c = 'Open',      // 🔹 Ensure "Open" is in picklist
            Severity__c = 'Medium',  // 🔹 Ensure "Medium" is in picklist
            Financial_Statement__c = fs.Id
        ));

        reviewsToInsert.add(new Review__c(
            Name = 'R-002',
            Comment__c = 'Validate expense consistency',
            Status__c = 'Open',
            Severity__c = 'High',
            Financial_Statement__c = fs.Id
        ));

        reviewsToInsert.add(new Review__c(
            Name = 'R-003',
            Comment__c = 'Check balance sheet totals',
            Status__c = 'Open',
            Severity__c = 'Low',
            Financial_Statement__c = fs.Id
        ));
    }

    if (!reviewsToInsert.isEmpty()) {
        insert reviewsToInsert;
    }
}
