/**
 * Minimal virtual trigger handler router with a static bypass set so
 * controlled data migrations or tests can skip specific handlers safely.
 */
public virtual class TriggerHandlerBase {
    private static Set<String> bypassedHandlers = new Set<String>();

    public static void bypass(String handlerName) {
        bypassedHandlers.add(handlerName);
    }

    public static void clearBypass(String handlerName) {
        bypassedHandlers.remove(handlerName);
    }

    public static Boolean isBypassed(String handlerName) {
        return bypassedHandlers.contains(handlerName);
    }

    public void run() {
        String name = getHandlerName();
        if (isBypassed(name)) {
            return;
        }
        if (Trigger.isBefore && Trigger.isInsert) {
            beforeInsert(Trigger.new);
        } else if (Trigger.isAfter && Trigger.isInsert) {
            afterInsert(Trigger.new, Trigger.newMap);
        } else if (Trigger.isBefore && Trigger.isUpdate) {
            beforeUpdate(Trigger.new, Trigger.oldMap);
        } else if (Trigger.isAfter && Trigger.isUpdate) {
            afterUpdate(Trigger.new, Trigger.oldMap);
        }
    }

    protected virtual String getHandlerName() {
        return String.valueOf(this).substringBefore(':');
    }

    protected virtual void beforeInsert(List<SObject> newList) {}
    protected virtual void afterInsert(List<SObject> newList, Map<Id, SObject> newMap) {}
    protected virtual void beforeUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {}
    protected virtual void afterUpdate(List<SObject> newList, Map<Id, SObject> oldMap) {}
}
