@IsTest
private class TriggerHandlerBaseTest {
    @IsTest
    static void filtersDuplicateRecordIdsSafely() {
        Task t1 = new Task(Subject = 'One', Status = 'Not Started');
        Task t2 = new Task(Subject = 'Two', Status = 'Not Started');
        insert new List<Task>{ t1, t2 };

        RecursionGuard.reset();
        List<SObject> firstPass = RecursionGuard.filterUnprocessed('TaskAfterUpdate', new List<SObject>{ t1 });
        List<SObject> secondPass = RecursionGuard.filterUnprocessed('TaskAfterUpdate', new List<SObject>{ t1, t2 });

        Assert.areEqual(1, firstPass.size(), 'First pass should include t1.');
        Assert.areEqual(1, secondPass.size(), 'Second pass should skip t1 and process only t2.');
        Assert.areEqual(t2.Id, secondPass[0].Id);
        Assert.isTrue(RecursionGuard.hasRun('TaskAfterUpdate', t1.Id));
    }

    @IsTest
    static void togglesHandlerBypassFlags() {
        TriggerHandlerBase.bypass('AccountTriggerHandler');
        Assert.isTrue(TriggerHandlerBase.isBypassed('AccountTriggerHandler'));

        TriggerHandlerBase.clearBypass('AccountTriggerHandler');
        Assert.isFalse(TriggerHandlerBase.isBypassed('AccountTriggerHandler'));
    }
}
