/**
 * Generic bulkified Batchable + Schedulable template.
 * Uses partial DML (Database.update with allOrNone = false) so a single
 * failing row never aborts an entire chunk, and tracks counts with Stateful.
 */
public with sharing class BatchRecordProcessor implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    public Integer processedCount = 0;
    public Integer successCount = 0;
    public Integer failureCount = 0;
    public List<String> errorSamples = new List<String>();

    private static final Integer MAX_ERROR_SAMPLES = 25;
    private static final Integer DEFAULT_BATCH_SIZE = 200;

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Description
            FROM Task
            WHERE Status != 'Completed'
            WITH USER_MODE
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Task> scope) {
        List<Task> toUpdate = new List<Task>();

        for (Task record : scope) {
            processedCount++;
            String existing = String.isBlank(record.Description) ? '' : record.Description + '\n';
            if (!existing.contains('[BatchReviewed]')) {
                record.Description = existing + '[BatchReviewed]';
                toUpdate.add(record);
            }
        }

        if (toUpdate.isEmpty()) {
            return;
        }

        List<Database.SaveResult> results = Database.update(toUpdate, false);
        for (Integer i = 0; i < results.size(); i++) {
            Database.SaveResult sr = results[i];
            if (sr.isSuccess()) {
                successCount++;
            } else {
                failureCount++;
                if (errorSamples.size() < MAX_ERROR_SAMPLES && !sr.getErrors().isEmpty()) {
                    errorSamples.add(toUpdate[i].Id + ': ' + sr.getErrors()[0].getMessage());
                }
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug(
            LoggingLevel.INFO,
            'BatchRecordProcessor finished. processed=' + processedCount +
            ', success=' + successCount +
            ', failed=' + failureCount
        );
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchRecordProcessor(), DEFAULT_BATCH_SIZE);
    }
}
