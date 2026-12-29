@IsTest
private class BatchRecordProcessorTest {
    @IsTest
    static void processesBulkRecordsSuccessfully() {
        List<Task> tasks = new List<Task>();
        for (Integer i = 0; i < 200; i++) {
            tasks.add(new Task(
                Subject = 'Sample Task ' + i,
                Status = 'Not Started',
                Priority = 'Normal'
            ));
        }
        insert tasks;

        Test.startTest();
        BatchRecordProcessor batch = new BatchRecordProcessor();
        Database.executeBatch(batch, 200);
        Test.stopTest();

        Integer tagged = [
            SELECT COUNT()
            FROM Task
            WHERE Subject LIKE 'Sample Task%' AND Description != null
        ];
        Assert.areEqual(200, tagged, 'All 200 records should be tagged by the batch job.');
    }

    @IsTest
    static void schedulesBatchExecution() {
        Test.startTest();
        String jobId = System.schedule(
            'BatchRecordProcessor Daily Test',
            '0 0 2 * * ?',
            new BatchRecordProcessor()
        );
        Test.stopTest();

        CronTrigger ct = [SELECT Id, State FROM CronTrigger WHERE Id = :jobId];
        Assert.areNotEqual(null, ct.Id, 'Scheduled job should be registered.');
    }
}
