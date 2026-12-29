/**
 * Set-based recursion guard keyed by handler name + record Id.
 * Safer than a single static Boolean because bulk operations split across
 * chunks of 200 records still run once per record.
 */
public class RecursionGuard {
    private static Map<String, Set<Id>> processedByKey = new Map<String, Set<Id>>();

    public static Boolean hasRun(String key, Id recordId) {
        if (String.isBlank(key) || recordId == null) {
            return false;
        }
        Set<Id> ids = processedByKey.get(key);
        return ids != null && ids.contains(recordId);
    }

    public static List<SObject> filterUnprocessed(String key, List<SObject> records) {
        List<SObject> eligible = new List<SObject>();
        if (records == null || records.isEmpty()) {
            return eligible;
        }
        Set<Id> ids = processedByKey.get(key);
        if (ids == null) {
            ids = new Set<Id>();
            processedByKey.put(key, ids);
        }
        for (SObject rec : records) {
            if (rec.Id == null || !ids.contains(rec.Id)) {
                eligible.add(rec);
                if (rec.Id != null) {
                    ids.add(rec.Id);
                }
            }
        }
        return eligible;
    }

    @TestVisible
    private static void reset() {
        processedByKey.clear();
    }
}
