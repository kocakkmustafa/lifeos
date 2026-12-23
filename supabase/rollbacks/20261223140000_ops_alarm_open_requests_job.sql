-- Way back of 20261223140000_ops_alarm_open_requests_job.sql, and before the one of
-- 20261223120000, or the job that is gone counts as late. The two rules are switched
-- off and not deleted: an alarm that is open then ends by itself.
update ops_private.rules set active = false where subject = 'ai-gateway-close-open-requests';
