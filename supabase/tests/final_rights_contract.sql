-- L2-107: who may do what on the final schema, complete and exact.
--
-- The other contracts each prove one object. This one proves that there is no
-- object besides them: every schema, table, view, sequence, column right,
-- function, policy, trigger, file bucket and scheduled job is listed below. A
-- new one that is not listed fails, and so does a listed one that is gone or
-- has another right. Adding a line is the moment to decide who may use the
-- object and to write its own negative test.
--
-- The platform's own schemas (auth, storage, cron ...) hold objects that change
-- with its version, so they are not listed one by one. Read there: every policy,
-- bucket and job; everything in graphql_public; client rights on the tables of
-- auth, vault, cron, net and supabase_functions; owner-rights functions in auth;
-- and each function, view or trigger that reaches our tables or functions.
-- Not read: tables added to the other platform schemas, a name that a function
-- builds from pieces, and what the listed functions do.
--
-- Not repeated here, because it is proven elsewhere:
--   rls_contract.sql                  one account against the rows of another, blind and forged writes
--   sync_recovery_contract.sql, tracker_erasure_contract.sql, mcp_readonly_contract.sql,
--   invitation_webhook_acl_contract.sql   the same for the objects with their own rules
--   store_*_contract.sql, delete_account_cleanup_rpc_contract.sql   what the server functions do
--
-- Runs on the local stack and on the replay with the default rights of a
-- hosted project (supabase/local/replay.py); both must give the same list.
-- Synthetic rows only, everything ends in ROLLBACK. Never on a real project.
\set ON_ERROR_STOP on

BEGIN;
-- Names in expressions come out with their schema, whatever the caller's path is.
SET LOCAL search_path = '';

CREATE TEMP TABLE _expected (line text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO _expected (line)
SELECT btrim(l) FROM regexp_split_to_table($list$
columns ai_gateway_private.policy service_role=w (singleton)
columns ai_gateway_private.totals service_role=w (admission_stopped,held_nano_usd,spent_nano_usd)
columns public.account_deletion_receipts service_role=a (idempotency_key,user_id)
columns public.account_deletion_receipts service_role=r (completed_at,idempotency_key,tables_processed,user_id,warnings)
columns public.account_deletion_receipts service_role=w (completed_at,tables_processed,warnings)
columns public.subscriptions authenticated=r (expires_at,grace_period_expires_at,last_notification_at,latest_transaction_id,original_transaction_id,product_id,status,tier,user_id)
columns public.subscriptions service_role=r (environment,expires_at,grace_period_expires_at,product_id,status,tier,user_id)
columns public.sync_pairing_sessions authenticated=a (requester_commitment_b64,requester_device_id,user_id)
columns public.sync_pairing_sessions authenticated=w (approved_wrapper_b64,approver_device_id,approver_public_key_b64,consumed_at,requester_key_digest_b64,requester_public_key_b64)
columns public.sync_pairing_sessions service_role=r (approved_at,consumed_at,expires_at,id)
columns public.sync_recovery_wrappers authenticated=a (generation,key_version,locator_b64,rotation_proof_b64,rotation_verifier_b64,user_id,wrapper_b64,wrapper_version)
columns public.sync_root_claims authenticated=a (key_check_b64,key_version,next_verifier_b64,origin,prev_proof_b64,prev_root_sealed_b64,user_id)
function ai_gateway_private.actual_usage_cost(jsonb,integer,integer) caller-rights service_role
function ai_gateway_private.budget_room(text,timestamp with time zone) owner-rights service_role
function ai_gateway_private.bump_policy_version() caller-rights
function ai_gateway_private.close_open_requests() caller-rights service_role
function ai_gateway_private.closing_time() caller-rights service_role
function ai_gateway_private.consent_active(uuid,text) caller-rights
function ai_gateway_private.consent_is_current(text,text,integer) caller-rights
function ai_gateway_private.consent_lock(uuid) caller-rights
function ai_gateway_private.count_spend() owner-rights
function ai_gateway_private.drop_trial_on_release() owner-rights
function ai_gateway_private.estimated_reserve(jsonb,integer) caller-rights service_role
function ai_gateway_private.keep_trial_keys(uuid,boolean,timestamp with time zone) owner-rights
function ai_gateway_private.keep_trial_on_address() owner-rights
function ai_gateway_private.keep_trial_on_use() owner-rights
function ai_gateway_private.remember_used_trial() owner-rights
function ai_gateway_private.trial_address(text) caller-rights
function ai_gateway_private.trial_keys(uuid) owner-rights
function ai_gateway_private.trial_owner(uuid) owner-rights
function ai_gateway_private.trial_used_before(uuid,timestamp with time zone) owner-rights service_role
function ai_gateway_private.usage_first_month(date) caller-rights
function ai_gateway_private.usage_mark_fits(text,date,date) caller-rights
function ai_gateway_private.usage_marks_follow_consent() owner-rights
function mcp_private.copy_is_valid(text[],text,text) caller-rights
function mcp_private.end_ended_copies() caller-rights
function mcp_private.limit_new_tokens() caller-rights
function ops_private.accept_rights() owner-rights
function ops_private.accept_send_job() owner-rights
function ops_private.alarm_mail_off() owner-rights
function ops_private.alarm_mail_on() owner-rights
function ops_private.backup_done(timestamp with time zone) owner-rights
function ops_private.budget_spent(date) owner-rights
function ops_private.call_sender() owner-rights
function ops_private.check_alarms() owner-rights
function ops_private.daily_due(timestamp with time zone,timestamp with time zone) caller-rights
function ops_private.encrypted_sync_count_usage() owner-rights
function ops_private.encrypted_sync_recount() caller-rights
function ops_private.encrypted_sync_usage_add(uuid,bigint,bigint,bigint,bigint,bigint,bigint) caller-rights
function ops_private.first_paid_notice() owner-rights
function ops_private.measure(ops_private.rules) owner-rights
function ops_private.plain_sync_remove(bigint,uuid,interval) caller-rights
function ops_private.plain_sync_state() caller-rights
function ops_private.rights_changed() owner-rights
function ops_private.rights_now() owner-rights
function ops_private.service_resume(text[],text) owner-rights
function ops_private.service_stop(text[],text) owner-rights
function ops_private.set_alarm(text,text,boolean,bigint,text) owner-rights
function ops_private.watch_budget(numeric,numeric) owner-rights
function public.ai_gateway_admission_stopped() caller-rights service_role
function public.ai_gateway_budget_status() owner-rights service_role
function public.ai_gateway_consent_grant(uuid,uuid,text,text[]) caller-rights service_role
function public.ai_gateway_consent_status(uuid,text) caller-rights service_role
function public.ai_gateway_consent_withdraw(uuid) caller-rights service_role
function public.ai_gateway_estimate_reservation(uuid,uuid,uuid,integer) caller-rights service_role
function public.ai_gateway_mark_uncertain(uuid,uuid,uuid) caller-rights service_role
function public.ai_gateway_policy() caller-rights service_role
function public.ai_gateway_purge_expired_requests(interval,integer) caller-rights service_role
function public.ai_gateway_quarantine(uuid,uuid,uuid,uuid) caller-rights service_role
function public.ai_gateway_reconcile(uuid,uuid,uuid,jsonb) caller-rights service_role
function public.ai_gateway_release(uuid,uuid,uuid) caller-rights service_role
function public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text,boolean) caller-rights service_role
function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[],boolean) caller-rights service_role
function public.ai_gateway_review_status(uuid) caller-rights service_role
function public.ai_gateway_settle(uuid,uuid,uuid,bigint,text) caller-rights service_role
function public.ai_gateway_settle_usage(uuid,uuid,uuid,jsonb) caller-rights service_role
function public.ai_gateway_uncertain_review_queue() caller-rights service_role
function public.consent_record(uuid,jsonb) owner-rights authenticated
function public.consume_household_invitation(text) owner-rights service_role
function public.delete_account_cleanup_step(uuid,text) owner-rights service_role
function public.encrypted_sync_records_current_root() caller-rights
function public.encrypted_sync_records_forbid_user_id_change() caller-rights anon authenticated service_role
function public.encrypted_sync_records_keep_format() caller-rights
function public.encrypted_sync_records_number_change() caller-rights
function public.erase_sync_records(uuid[]) caller-rights authenticated
function public.erase_tracker_records(uuid[],uuid[],uuid[]) caller-rights authenticated
function public.lifeos_guard_erased_tracker_record() caller-rights authenticated service_role
function public.mcp_access_log(text) owner-rights authenticated
function public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text) owner-rights authenticated
function public.mcp_client_facts(text,text) owner-rights authenticated
function public.mcp_log(text,text,text,integer,text) owner-rights service_role
function public.mcp_recheck(text,text) owner-rights service_role
function public.mcp_redeem(text,text,text,text,text) owner-rights service_role
function public.mcp_refresh(text,text[],text,text) owner-rights authenticated
function public.mcp_resolve(text,text) owner-rights service_role
function public.mcp_revoke(text) owner-rights authenticated
function public.ops_alarm_failed(uuid,integer) owner-rights service_role
function public.ops_alarm_sent(uuid) owner-rights service_role
function public.ops_alarm_status() owner-rights service_role
function public.ops_alarm_take() owner-rights service_role
function public.ops_call_refused(text,integer) owner-rights service_role
function public.ping() caller-rights anon
function public.purge_expired_server_records(integer) owner-rights service_role
function public.purge_sync_pairing_sessions(interval) caller-rights service_role
function public.redrive_failed_subscription_writes(integer,integer) owner-rights
function public.server_record_period(text) caller-rights service_role
function public.server_record_periods() caller-rights service_role
function public.server_records_overdue(interval) owner-rights service_role
function public.service_open(text) owner-rights service_role
function public.set_updated_at() caller-rights anon authenticated service_role
function public.store_account_gone(uuid,uuid) owner-rights service_role
function public.store_subscription_bind_owner(text,text,uuid) owner-rights service_role
function public.store_subscription_lookup(text,text) owner-rights service_role
function public.store_subscription_write(jsonb) owner-rights service_role
function public.subscriptions_reject_stale_notification() caller-rights anon authenticated service_role
function public.usage_mark(uuid,text,date) owner-rights authenticated
function public.sync_end_other_sign_ins() owner-rights authenticated
function public.sync_open() owner-rights authenticated
function public.sync_pairing_sessions_guard() caller-rights
function public.sync_recovery_wrappers_current_root() caller-rights
function public.sync_recovery_wrappers_guard() caller-rights
function public.sync_root_claims_guard() caller-rights
function public.sync_root_claims_owner() caller-rights
function public.sync_sign_in_ok() owner-rights authenticated
function public.webhook_event_insert(text,text,uuid,text,text,text,text,jsonb,jsonb) owner-rights service_role
function public.webhook_event_outcome(text,text) owner-rights service_role
function public.webhook_event_release(text,text) owner-rights service_role
function public.webhook_event_settle(text,text,text) owner-rights service_role
policy ai_gateway_private.consents backend_only ALL service_role using true check true
policy ai_gateway_private.manual_reviews review_backend_insert INSERT service_role using - check true
policy ai_gateway_private.manual_reviews review_backend_read SELECT service_role using true check -
policy ai_gateway_private.policy backend_only ALL service_role using true check true
policy ai_gateway_private.requests backend_only ALL service_role using true check true
policy ai_gateway_private.terminal_receipts backend_receipt_insert INSERT service_role using - check true
policy ai_gateway_private.terminal_receipts backend_receipt_read SELECT service_role using true check -
policy ai_gateway_private.totals backend_only ALL service_role using true check true
policy public.ai_memory_facts ai_memory_facts_self_delete DELETE public using own check -
policy public.ai_memory_facts ai_memory_facts_self_insert INSERT public using - check own
policy public.ai_memory_facts ai_memory_facts_self_select SELECT public using own check -
policy public.ai_memory_facts ai_memory_facts_self_update UPDATE public using own check own
policy public.ai_memory_facts sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.daily_snapshots daily_snapshots_self_delete DELETE public using own check -
policy public.daily_snapshots daily_snapshots_self_insert INSERT public using - check own
policy public.daily_snapshots daily_snapshots_self_select SELECT public using own check -
policy public.daily_snapshots daily_snapshots_self_update UPDATE public using own check own
policy public.daily_snapshots sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.device_health_kit device_health_kit_self_delete DELETE public using own check -
policy public.device_health_kit device_health_kit_self_insert INSERT public using - check own
policy public.device_health_kit device_health_kit_self_select SELECT public using own check -
policy public.device_health_kit device_health_kit_self_update UPDATE public using own check own
policy public.device_health_kit sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.encrypted_sync_records encrypted_sync_records_delete_own DELETE public using own check -
policy public.encrypted_sync_records encrypted_sync_records_insert_own INSERT public using - check own
policy public.encrypted_sync_records encrypted_sync_records_select_own SELECT public using own check -
policy public.encrypted_sync_records encrypted_sync_records_update_own UPDATE public using own check own
policy public.encrypted_sync_records sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.encrypted_sync_records sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.household_invitations household_invitations_owner_insert INSERT public using - check ((invited_by=auth.uid())AND(EXISTS(SELECT1FROMpublic.householdshWHERE((h.id=household_invitations.household_id)AND(h.owner_id=auth.uid())))))
policy public.household_invitations household_invitations_owner_select SELECT public using (EXISTS(SELECT1FROMpublic.householdshWHERE((h.id=household_invitations.household_id)AND(h.owner_id=auth.uid())))) check -
policy public.household_members household_members_owner_delete DELETE public using (EXISTS(SELECT1FROMpublic.householdshWHERE((h.id=household_members.household_id)AND(h.owner_id=auth.uid())))) check -
policy public.household_members household_members_owner_insert INSERT public using - check (EXISTS(SELECT1FROMpublic.householdshWHERE((h.id=household_members.household_id)AND(h.owner_id=auth.uid()))))
policy public.household_members household_members_self_select SELECT public using ((user_id=auth.uid())OR(EXISTS(SELECT1FROMpublic.householdshWHERE((h.id=household_members.household_id)AND(h.owner_id=auth.uid()))))) check -
policy public.household_members household_members_self_update UPDATE public using own check -
policy public.households households_member_select SELECT public using ((EXISTS(SELECT1FROMpublic.household_membersmWHERE((m.household_id=households.id)AND(m.user_id=auth.uid())AND(m.deleted_atISNULL))))AND(deleted_atISNULL)) check -
policy public.households households_owner_insert INSERT public using - check (owner_id=auth.uid())
policy public.households households_owner_select SELECT public using ((owner_id=auth.uid())AND(deleted_atISNULL)) check -
policy public.households households_owner_update UPDATE public using (owner_id=auth.uid()) check -
policy public.subscriptions subscriptions_self_select SELECT public using own check -
policy public.sync_access sync_access_select_own SELECT authenticated using own check -
policy public.sync_access sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.sync_access sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.sync_pairing_sessions sync_pairing_sessions_insert_own INSERT public using - check own
policy public.sync_pairing_sessions sync_pairing_sessions_select_own SELECT public using own check -
policy public.sync_pairing_sessions sync_pairing_sessions_update_own UPDATE public using own check own
policy public.sync_pairing_sessions sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.sync_pairing_sessions sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.sync_recovery_wrappers sync_recovery_wrappers_delete_superseded DELETE public using ((auth.uid()=user_id)AND(EXISTS(SELECT1FROMpublic.sync_recovery_wrappersnWHERE((n.user_id=sync_recovery_wrappers.user_id)AND(n.generation>sync_recovery_wrappers.generation)AND(n.created_at<(now()-'7days'::interval)))))) check -
policy public.sync_recovery_wrappers sync_recovery_wrappers_insert_own INSERT public using - check own
policy public.sync_recovery_wrappers sync_recovery_wrappers_keep_after_take_back DELETE RESTRICTIVE authenticated using (NOT(EXISTS(SELECT1FROMpublic.sync_root_claimscWHERE((c.user_id=sync_recovery_wrappers.user_id)AND(c.origin='back'::text)AND(c.key_version>sync_recovery_wrappers.key_version))))) check -
policy public.sync_recovery_wrappers sync_recovery_wrappers_keep_before_restart DELETE RESTRICTIVE authenticated using (NOT(EXISTS(SELECT1FROMpublic.sync_root_claimscWHERE((c.user_id=sync_recovery_wrappers.user_id)AND(c.origin='restart'::text)AND(c.key_version>sync_recovery_wrappers.key_version))))) check -
policy public.sync_recovery_wrappers sync_recovery_wrappers_select_own SELECT public using own check -
policy public.sync_recovery_wrappers sync_sign_in ALL RESTRICTIVE authenticated using CASEWHEN(auth.uid()=user_id)THENpublic.sync_sign_in_ok()ELSEfalseEND check CASEWHEN(auth.uid()=user_id)THENpublic.sync_sign_in_ok()ELSEfalseEND
policy public.sync_recovery_wrappers sync_stop ALL RESTRICTIVE authenticated using public.sync_open() check public.sync_open()
policy public.sync_root_claims sync_root_claims_insert_own INSERT public using - check own
policy public.sync_root_claims sync_root_claims_select_own SELECT public using own check -
policy public.sync_root_claims sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.sync_root_claims sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.tracker_entries sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.tracker_entries sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.tracker_entries tracker_entries_delete_own DELETE public using own check -
policy public.tracker_entries tracker_entries_insert_own INSERT public using - check own
policy public.tracker_entries tracker_entries_select_own SELECT public using own check -
policy public.tracker_entries tracker_entries_update_own UPDATE public using own check own
policy public.tracker_erasure_markers sync_sign_in INSERT RESTRICTIVE authenticated using - check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.tracker_erasure_markers sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.tracker_erasure_markers tracker_erasure_markers_insert_own INSERT authenticated using - check own
policy public.tracker_erasure_markers tracker_erasure_markers_select_own SELECT authenticated using own check -
policy public.trackers sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.trackers sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.trackers trackers_delete_own DELETE public using own check -
policy public.trackers trackers_insert_own INSERT public using - check own
policy public.trackers trackers_select_own SELECT public using own check -
policy public.trackers trackers_update_own UPDATE public using own check own
policy public.user_categories sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.user_categories sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.user_categories user_categories_delete_own DELETE authenticated using own check -
policy public.user_categories user_categories_insert_own INSERT authenticated using - check own
policy public.user_categories user_categories_select_own SELECT authenticated using own check -
policy public.user_categories user_categories_update_own UPDATE authenticated using own check own
policy public.user_entries sync_sign_in ALL RESTRICTIVE authenticated using (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok) check (SELECTpublic.sync_sign_in_ok()ASsync_sign_in_ok)
policy public.user_entries sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.user_entries user_entries_delete_own DELETE authenticated using own check -
policy public.user_entries user_entries_insert_own INSERT authenticated using - check own
policy public.user_entries user_entries_select_own SELECT authenticated using own check -
policy public.user_entries user_entries_update_own UPDATE authenticated using own check own
policy public.user_profiles sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.user_profiles user_profiles_delete_own DELETE public using own check -
policy public.user_profiles user_profiles_insert_own INSERT public using - check own
policy public.user_profiles user_profiles_select_own SELECT public using own check -
policy public.user_profiles user_profiles_self_delete DELETE public using own check -
policy public.user_profiles user_profiles_self_insert INSERT public using - check own
policy public.user_profiles user_profiles_self_select SELECT public using own check -
policy public.user_profiles user_profiles_self_update UPDATE public using own check own
policy public.user_profiles user_profiles_update_own UPDATE public using own check own
policy public.weekly_insights sync_stop ALL RESTRICTIVE authenticated using (SELECTpublic.sync_open()ASsync_open) check (SELECTpublic.sync_open()ASsync_open)
policy public.weekly_insights weekly_insights_self_delete DELETE public using own check -
policy public.weekly_insights weekly_insights_self_insert INSERT public using - check own
policy public.weekly_insights weekly_insights_self_select SELECT public using own check -
policy public.weekly_insights weekly_insights_self_update UPDATE public using own check own
role anon
role authenticated
role service_role BYPASSRLS
schema ai_gateway_private service_role=U
schema mcp_private service_role=U
schema ops_private
schema public anon=U authenticated=U service_role=U
sequence ai_gateway_private.consent_decisions_id_seq
sequence mcp_private.access_log_id_seq
sequence ops_private.alarms_id_seq
sequence ops_private.notices_id_seq
sequence ops_private.service_stop_log_id_seq
table ai_gateway_private.budget_alerts
table ai_gateway_private.consent_decisions
table ai_gateway_private.consents service_role=raw
table ai_gateway_private.manual_reviews service_role=ra
table ai_gateway_private.policy service_role=r
table ai_gateway_private.requests service_role=rawd
table ai_gateway_private.spend_days
table ai_gateway_private.terminal_receipts service_role=ra
table ai_gateway_private.totals service_role=r
table ai_gateway_private.usage_marks
table ai_gateway_private.trial_key_secret
table ai_gateway_private.used_trials
table mcp_private.access_log service_role=r
table mcp_private.clients
table mcp_private.snapshots service_role=rd
table mcp_private.tokens service_role=rd
table ops_private.accepted_rights
table ops_private.alarms
table ops_private.backup_state
table ops_private.budget_days
table ops_private.encrypted_sync_quota
table ops_private.encrypted_sync_usage
table ops_private.first_paid
table ops_private.notices
table ops_private.refused_calls
table ops_private.rules
table ops_private.service_stop_log
table ops_private.service_stops
table ops_private.watcher
table public.account_deletion_receipts
table public.ai_memory_facts
table public.daily_snapshots
table public.device_health_kit
table public.encrypted_sync_records authenticated=rawd
table public.household_invitations
table public.household_members
table public.households
table public.subscriptions
table public.sync_access authenticated=r
table public.sync_pairing_sessions authenticated=r service_role=d
table public.sync_recovery_wrappers authenticated=rd
table public.sync_root_claims authenticated=r
table public.tracker_entries authenticated=rawd
table public.tracker_erasure_markers authenticated=ra
table public.trackers authenticated=rawd
table public.user_categories authenticated=rawd
table public.user_entries authenticated=rawd
table public.user_profiles
table public.webhook_events
table public.weekly_insights
trigger drop_trial_on_release AFTER UPDATE OF state ON ai_gateway_private.requests FOR EACH ROW WHEN (((new.plan = 'trial'::text) AND (new.state = 'released'::text) AND (old.state IS DISTINCT FROM 'released'::text))) EXECUTE FUNCTION ai_gateway_private.drop_trial_on_release()
trigger keep_trial_on_address AFTER UPDATE OF email ON auth.users FOR EACH ROW EXECUTE FUNCTION ai_gateway_private.keep_trial_on_address()
trigger keep_trial_on_use AFTER INSERT ON ai_gateway_private.requests FOR EACH ROW WHEN ((new.plan = 'trial'::text)) EXECUTE FUNCTION ai_gateway_private.keep_trial_on_use()
trigger lifeos_erasure_guard BEFORE INSERT OR UPDATE ON public.encrypted_sync_records FOR EACH ROW EXECUTE FUNCTION public.lifeos_guard_erased_tracker_record()
trigger lifeos_erasure_guard BEFORE INSERT OR UPDATE ON public.tracker_entries FOR EACH ROW EXECUTE FUNCTION public.lifeos_guard_erased_tracker_record()
trigger lifeos_erasure_guard BEFORE INSERT OR UPDATE ON public.tracker_erasure_markers FOR EACH ROW EXECUTE FUNCTION public.lifeos_guard_erased_tracker_record()
trigger lifeos_erasure_guard BEFORE INSERT OR UPDATE ON public.trackers FOR EACH ROW EXECUTE FUNCTION public.lifeos_guard_erased_tracker_record()
trigger policy_version_changed BEFORE UPDATE ON ai_gateway_private.policy FOR EACH ROW EXECUTE FUNCTION ai_gateway_private.bump_policy_version()
trigger remember_used_trial BEFORE DELETE ON auth.users FOR EACH ROW EXECUTE FUNCTION ai_gateway_private.remember_used_trial()
trigger spend_counted AFTER INSERT OR UPDATE OF reserved_nano_usd, cost_nano_usd, created_at, plan ON ai_gateway_private.requests FOR EACH ROW EXECUTE FUNCTION ai_gateway_private.count_spend()
trigger subscriptions_reject_stale_notification BEFORE UPDATE ON public.subscriptions FOR EACH ROW EXECUTE FUNCTION public.subscriptions_reject_stale_notification()
trigger trg_encrypted_sync_records_current_root BEFORE INSERT OR UPDATE ON public.encrypted_sync_records FOR EACH ROW EXECUTE FUNCTION public.encrypted_sync_records_current_root()
trigger trg_encrypted_sync_records_forbid_user_id_change BEFORE UPDATE ON public.encrypted_sync_records FOR EACH ROW EXECUTE FUNCTION public.encrypted_sync_records_forbid_user_id_change()
trigger trg_encrypted_sync_records_keep_format BEFORE UPDATE ON public.encrypted_sync_records FOR EACH ROW WHEN ((new.schema_version < old.schema_version)) EXECUTE FUNCTION public.encrypted_sync_records_keep_format()
trigger trg_encrypted_sync_records_number_change BEFORE INSERT OR UPDATE ON public.encrypted_sync_records FOR EACH ROW EXECUTE FUNCTION public.encrypted_sync_records_number_change()
trigger trg_encrypted_sync_records_usage_delete AFTER DELETE ON public.encrypted_sync_records REFERENCING OLD TABLE AS old_rows FOR EACH STATEMENT EXECUTE FUNCTION ops_private.encrypted_sync_count_usage()
trigger trg_encrypted_sync_records_usage_insert AFTER INSERT ON public.encrypted_sync_records REFERENCING NEW TABLE AS new_rows FOR EACH STATEMENT EXECUTE FUNCTION ops_private.encrypted_sync_count_usage()
trigger trg_encrypted_sync_records_usage_update AFTER UPDATE ON public.encrypted_sync_records REFERENCING OLD TABLE AS old_rows NEW TABLE AS new_rows FOR EACH STATEMENT EXECUTE FUNCTION ops_private.encrypted_sync_count_usage()
trigger trg_mcp_tokens_limit_new BEFORE INSERT ON mcp_private.tokens FOR EACH ROW EXECUTE FUNCTION mcp_private.limit_new_tokens()
trigger trg_sync_pairing_sessions_guard BEFORE INSERT OR UPDATE ON public.sync_pairing_sessions FOR EACH ROW EXECUTE FUNCTION public.sync_pairing_sessions_guard()
trigger trg_sync_recovery_wrappers_current_root BEFORE INSERT ON public.sync_recovery_wrappers FOR EACH ROW EXECUTE FUNCTION public.sync_recovery_wrappers_current_root()
trigger trg_sync_recovery_wrappers_guard BEFORE INSERT OR UPDATE ON public.sync_recovery_wrappers FOR EACH ROW EXECUTE FUNCTION public.sync_recovery_wrappers_guard()
trigger trg_sync_root_claims_a_owner BEFORE INSERT ON public.sync_root_claims FOR EACH ROW EXECUTE FUNCTION public.sync_root_claims_owner()
trigger trg_sync_root_claims_guard BEFORE INSERT OR UPDATE ON public.sync_root_claims FOR EACH ROW EXECUTE FUNCTION public.sync_root_claims_guard()
trigger usage_marks_follow_consent AFTER INSERT ON ai_gateway_private.consent_decisions FOR EACH ROW WHEN ((new.purpose = 'usage_count'::text)) EXECUTE FUNCTION ai_gateway_private.usage_marks_follow_consent()
view ai_gateway_private.v_request_counters_by_plan
view ops_private.plain_sync_rows
view public.admin_health_summary service_role=r
view public.v_subscribers_by_environment
view public.v_tracker_daily_agg
view public.v_unattributed_purchases
view public.v_webhook_dead_letters
$list$, E'\n') l
 WHERE btrim(l) <> '' AND btrim(l) NOT LIKE '#%';

-- Schemas that the platform brings along. Everything else is ours.
CREATE TEMP TABLE _platform (name text PRIMARY KEY) ON COMMIT DROP;
INSERT INTO _platform SELECT unnest(ARRAY['information_schema','auth','storage','extensions','graphql',
  'graphql_public','realtime','_realtime','vault','pgsodium','pgsodium_masks','supabase_migrations',
  'supabase_functions','cron','net','pgbouncer','_analytics','_supavisor']);

CREATE TEMP TABLE _ours ON COMMIT DROP AS
SELECT oid, nspname FROM pg_catalog.pg_namespace
 WHERE nspname NOT LIKE 'pg\_%' AND nspname NOT IN (SELECT name FROM _platform);

CREATE TEMP TABLE _roles (pos int, role text) ON COMMIT DROP;
INSERT INTO _roles VALUES (1, 'anon'), (2, 'authenticated'), (3, 'service_role');

-- An owner check in any of its spellings is "own"; every other condition is
-- listed in full, without blanks.
CREATE FUNCTION pg_temp.condition(expression text) RETURNS text LANGUAGE sql AS $f$
  SELECT CASE
    WHEN e IS NULL THEN '-'
    WHEN e IN ('(auth.uid()=user_id)', '(user_id=auth.uid())', '((SELECTauth.uid()ASuid)=user_id)') THEN 'own'
    ELSE e END
  FROM (SELECT pg_catalog.regexp_replace(expression, '\s', '', 'g') AS e) x
$f$;

CREATE TEMP TABLE _actual (line text) ON COMMIT DROP;

INSERT INTO _actual
SELECT 'schema ' || o.nspname || coalesce(string_agg(' ' || r.role || '=' || x.p, '' ORDER BY r.pos), '')
  FROM _ours o CROSS JOIN _roles r
 CROSS JOIN LATERAL (SELECT nullif(
         CASE WHEN has_schema_privilege(r.role, o.oid, 'USAGE') THEN 'U' ELSE '' END
      || CASE WHEN has_schema_privilege(r.role, o.oid, 'USAGE WITH GRANT OPTION') THEN '*' ELSE '' END
      || CASE WHEN has_schema_privilege(r.role, o.oid, 'CREATE') THEN 'C' ELSE '' END
      || CASE WHEN has_schema_privilege(r.role, o.oid, 'CREATE WITH GRANT OPTION') THEN '*' ELSE '' END, '') AS p) x
 GROUP BY o.nspname;

CREATE TEMP TABLE _relations ON COMMIT DROP AS
SELECT c.oid, format('%I.%I', o.nspname, c.relname) AS name, c.relkind, c.relrowsecurity, c.reloptions, c.relacl
  FROM pg_catalog.pg_class c JOIN _ours o ON o.oid = c.relnamespace
 WHERE c.relkind IN ('r', 'p', 'v', 'm', 'f', 'S')
   AND NOT EXISTS (SELECT 1 FROM pg_catalog.pg_depend d
                    WHERE d.classid = 'pg_catalog.pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e');

-- Rights as they work, with everything that comes through PUBLIC. The letters
-- are PostgreSQL's own: r read, a insert, w update, d delete, D truncate,
-- x references, t trigger, m maintain, U use, * may pass it on.
INSERT INTO _actual
SELECT CASE t.relkind WHEN 'S' THEN 'sequence' WHEN 'v' THEN 'view' WHEN 'm' THEN 'matview'
                      WHEN 'f' THEN 'foreign' ELSE 'table' END
       || ' ' || t.name
       || CASE WHEN t.relkind IN ('r', 'p') AND NOT t.relrowsecurity THEN ' NO-ROW-SECURITY' ELSE '' END
       || CASE WHEN t.relkind = 'v' AND NOT coalesce('security_invoker=true' = ANY (t.reloptions)
                                                     OR 'security_invoker=on' = ANY (t.reloptions), false)
               THEN ' OWNER-RIGHTS' ELSE '' END
       || coalesce((
    SELECT string_agg(' ' || r.role || '=' || x.p, '' ORDER BY r.pos)
      FROM _roles r
     CROSS JOIN LATERAL (
       SELECT string_agg(v.letter || CASE
                WHEN t.relkind = 'S' AND has_sequence_privilege(r.role, t.oid, v.name || ' WITH GRANT OPTION') THEN '*'
                WHEN t.relkind <> 'S' AND has_table_privilege(r.role, t.oid, v.name || ' WITH GRANT OPTION') THEN '*'
                ELSE '' END, '' ORDER BY v.pos) AS p
         FROM (VALUES (1, 'r', 'SELECT'), (2, 'a', 'INSERT'), (3, 'w', 'UPDATE'), (4, 'd', 'DELETE'),
                      (5, 'D', 'TRUNCATE'), (6, 'x', 'REFERENCES'), (7, 't', 'TRIGGER'),
                      (8, 'm', 'MAINTAIN'), (9, 'U', 'USAGE')) v(pos, letter, name)
        WHERE CASE
                WHEN t.relkind = 'S' THEN v.name IN ('SELECT', 'UPDATE', 'USAGE')
                                      AND has_sequence_privilege(r.role, t.oid, v.name)
                WHEN v.name = 'USAGE' THEN false
                WHEN v.name = 'MAINTAIN' AND current_setting('server_version_num')::int < 170000 THEN false
                ELSE has_table_privilege(r.role, t.oid, v.name) END) x
     WHERE x.p IS NOT NULL), '')
  FROM _relations t;

INSERT INTO _actual
SELECT format('columns %s %s=%s (%s)', t.name,
              CASE a.grantee WHEN 0 THEN 'PUBLIC' ELSE pg_get_userbyid(a.grantee)::text END,
              CASE a.privilege_type WHEN 'SELECT' THEN 'r' WHEN 'INSERT' THEN 'a' WHEN 'UPDATE' THEN 'w'
                                    ELSE a.privilege_type END || CASE WHEN a.is_grantable THEN '*' ELSE '' END,
              string_agg(c.attname::text, ',' ORDER BY c.attname::text COLLATE "C"))
  FROM _relations t
  JOIN pg_catalog.pg_attribute c ON c.attrelid = t.oid AND c.attnum > 0 AND NOT c.attisdropped
 CROSS JOIN LATERAL aclexplode(c.attacl) a
 GROUP BY t.name, a.grantee, a.privilege_type, a.is_grantable;

CREATE TEMP TABLE _functions ON COMMIT DROP AS
SELECT p.oid, format('%I.%I', o.nspname, p.proname) AS name, p.proargtypes::oid[] AS args, p.prosecdef,
       p.prokind, p.proconfig, p.proacl
  FROM pg_catalog.pg_proc p JOIN _ours o ON o.oid = p.pronamespace
 WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_depend d
                    WHERE d.classid = 'pg_catalog.pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e');

INSERT INTO _actual
SELECT format('function %s(%s) %s%s%s', f.name,
              (SELECT coalesce(string_agg(format_type(a.t, NULL), ',' ORDER BY a.pos), '')
                 FROM unnest(f.args) WITH ORDINALITY AS a(t, pos)),
              CASE WHEN f.prosecdef THEN 'owner-rights' ELSE 'caller-rights' END,
              CASE WHEN EXISTS (SELECT 1 FROM unnest(f.proconfig) c WHERE c = 'search_path=""')
                   THEN '' ELSE ' OPEN-SEARCH-PATH' END,
              (SELECT coalesce(string_agg(' ' || r.role || CASE
                        WHEN has_function_privilege(r.role, f.oid, 'EXECUTE WITH GRANT OPTION') THEN '*' ELSE '' END,
                        '' ORDER BY r.pos), '')
                 FROM _roles r WHERE has_function_privilege(r.role, f.oid, 'EXECUTE')))
  FROM _functions f;

INSERT INTO _actual
SELECT format('policy %I.%I %s %s%s %s using %s check %s', p.schemaname, p.tablename, p.policyname, p.cmd,
              CASE p.permissive WHEN 'PERMISSIVE' THEN '' ELSE ' ' || p.permissive END,
              array_to_string(p.roles, '+'), pg_temp.condition(p.qual), pg_temp.condition(p.with_check))
  FROM pg_catalog.pg_policies p
 WHERE p.schemaname <> 'cron'; -- pg_cron brings its own

INSERT INTO _actual
SELECT format('trigger %s%s', substr(pg_get_triggerdef(g.oid), length('CREATE TRIGGER ') + 1),
              CASE g.tgenabled WHEN 'O' THEN '' ELSE ' DISABLED-OR-CHANGED' END)
  FROM pg_catalog.pg_trigger g
 WHERE NOT g.tgisinternal
   AND (g.tgrelid IN (SELECT oid FROM _relations) OR g.tgfoid IN (SELECT oid FROM _functions));

INSERT INTO _actual
SELECT format('rule %s on %s', w.rulename, t.name)
  FROM _relations t JOIN pg_catalog.pg_rewrite w ON w.ev_class = t.oid AND w.rulename <> '_RETURN';

-- Functions, views and tables of ours in a schema of the platform. graphql_public
-- is open to the API like public, so there everything counts except the one
-- function the platform keeps in it. Elsewhere a function counts when it names
-- something of ours with its schema, or without it and with its owner's rights.
INSERT INTO _actual
SELECT format('platform function %s%s', p.oid::regprocedure, CASE WHEN p.prosecdef THEN ' owner-rights' ELSE '' END)
  FROM pg_catalog.pg_proc p JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
 WHERE n.nspname IN (SELECT name FROM _platform) AND n.nspname <> 'information_schema'
   AND (p.prosrc ~* '\m(public|mcp_private|ai_gateway_private|ops_private)"?\s*\.'
        OR (n.nspname = 'graphql_public' AND (p.prosecdef OR p.proname <> 'graphql'))
        OR (p.prosecdef
            AND NOT EXISTS (SELECT 1 FROM pg_catalog.pg_depend d
                             WHERE d.classid = 'pg_catalog.pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e')
            AND (n.nspname = 'auth' OR p.prosrc ~* '\mauth"?\s*\.\s*"?users\M'
                 OR EXISTS (SELECT 1 FROM pg_catalog.pg_class c
                             WHERE c.oid IN (SELECT oid FROM _relations) AND p.prosrc ~* ('\m' || c.relname || '\M'))
                 OR EXISTS (SELECT 1 FROM pg_catalog.pg_proc f
                             WHERE f.oid IN (SELECT oid FROM _functions) AND p.prosrc ~* ('\m' || f.proname || '\M'))))
        OR EXISTS (SELECT 1 FROM pg_catalog.pg_depend d WHERE d.classid = 'pg_catalog.pg_proc'::regclass
                      AND d.objid = p.oid AND (d.refobjid IN (SELECT oid FROM _relations) OR d.refobjid IN (SELECT oid FROM _functions))))
UNION
SELECT format('platform view %s', w.ev_class::regclass)
  FROM pg_catalog.pg_rewrite w
  JOIN pg_catalog.pg_depend d ON d.classid = 'pg_catalog.pg_rewrite'::regclass AND d.objid = w.oid
 WHERE (d.refobjid IN (SELECT oid FROM _relations) OR d.refobjid IN (SELECT oid FROM _functions))
   AND w.ev_class NOT IN (SELECT oid FROM _relations)
UNION
SELECT format('platform table %I.%I', n.nspname, c.relname)
  FROM pg_catalog.pg_class c JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
 WHERE n.nspname = 'graphql_public' AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
UNION
SELECT format('platform table %I.%I %s=%s', n.nspname, c.relname, CASE a.grantee WHEN 0 THEN 'PUBLIC' ELSE pg_get_userbyid(a.grantee)::text END,
              a.privilege_type)
  FROM pg_catalog.pg_class c
  JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
  LEFT JOIN pg_catalog.pg_attribute k ON k.attrelid = c.oid AND k.attacl IS NOT NULL
 CROSS JOIN LATERAL (SELECT * FROM aclexplode(c.relacl) UNION ALL SELECT * FROM aclexplode(k.attacl)) a
 WHERE n.nspname IN ('auth', 'vault', 'cron', 'net', 'supabase_functions') AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
   -- The platform opens these itself: two tables by name, and what the
   -- extensions pg_cron and pg_net give to PUBLIC on their own tables.
   AND NOT (n.nspname = 'supabase_functions' AND c.relname IN ('hooks', 'migrations'))
   AND (a.grantee IN ('anon'::regrole, 'authenticated'::regrole)
        OR (a.grantee = 0 AND NOT (n.nspname IN ('cron', 'net') AND EXISTS (
              SELECT 1 FROM pg_catalog.pg_depend d
               WHERE d.classid = 'pg_catalog.pg_class'::regclass AND d.objid = c.oid AND d.deptype = 'e'))));

-- An extension in a schema of ours puts its functions behind the API.
INSERT INTO _actual
SELECT format('extension %s in %s', e.extname, o.nspname) FROM pg_catalog.pg_extension e JOIN _ours o ON o.oid = e.extnamespace;

-- Tables whose changes are sent out.
INSERT INTO _actual
SELECT format('publication %s sends %I.%I', p.pubname, p.schemaname, p.tablename)
  FROM pg_catalog.pg_publication_tables p WHERE p.schemaname IN (SELECT nspname FROM _ours);

-- The platform's own roles.
CREATE TEMP TABLE _platform_roles ON COMMIT DROP AS
SELECT oid FROM pg_catalog.pg_roles
 WHERE rolname IN ('postgres', 'authenticator', 'dashboard_user', 'pgbouncer', 'pgtle_admin')
    OR rolname LIKE 'supabase\_%' OR rolname LIKE 'pgsodium\_%' OR rolname LIKE 'pg\_%'
    OR rolname LIKE 'cli\_login\_%' OR oid = 10; -- 10: whoever set up the server

-- What a role may do beside its rights on objects: the three always, any
-- other one that is not the platform's as soon as it has such a power.
INSERT INTO _actual
SELECT format('role %s%s%s%s%s%s%s%s', r.rolname, CASE WHEN r.rolsuper THEN ' SUPERUSER' ELSE '' END,
              CASE WHEN r.rolcanlogin THEN ' LOGIN' ELSE '' END, CASE WHEN r.rolreplication THEN ' REPLICATION' ELSE '' END,
              CASE WHEN r.rolbypassrls THEN ' BYPASSRLS' ELSE '' END, CASE WHEN r.rolcreaterole THEN ' CREATEROLE' ELSE '' END,
              CASE WHEN r.rolcreatedb THEN ' CREATEDB' ELSE '' END,
              CASE WHEN has_database_privilege(r.oid, current_database(), 'CREATE') THEN ' CREATE-SCHEMA' ELSE '' END)
  FROM pg_catalog.pg_roles r
 WHERE r.rolname IN (SELECT role FROM _roles)
    OR (r.oid NOT IN (SELECT oid FROM _platform_roles)
        AND (r.rolsuper OR r.rolreplication OR r.rolbypassrls OR r.rolcreaterole OR r.rolcreatedb
             OR has_database_privilege(r.oid, current_database(), 'CREATE')));

-- A right for any other role than the three above.
INSERT INTO _actual
SELECT DISTINCT 'other role ' || pg_get_userbyid(a.grantee) || ' on ' || x.name
  FROM (SELECT name, relacl AS acl, oid, 'pg_class' AS kind FROM _relations
        UNION ALL SELECT name, proacl, oid, 'pg_proc' FROM _functions
        UNION ALL SELECT 'schema ' || o.nspname, n.nspacl, o.oid, 'pg_namespace'
                    FROM _ours o JOIN pg_catalog.pg_namespace n USING (oid)) x
 CROSS JOIN LATERAL aclexplode(x.acl) a
 WHERE a.grantee <> 0
   AND pg_get_userbyid(a.grantee) <> ALL (ARRAY['postgres', 'pg_database_owner', 'anon', 'authenticated', 'service_role']);

-- What the next table or sequence would start with. A new function is caught by its own line
-- above; what functions start with is not listed.
INSERT INTO _actual
SELECT format('default %s %s=%s', CASE d.defaclobjtype WHEN 'r' THEN 'tables' ELSE 'sequences' END,
              CASE a.grantee WHEN 0 THEN 'PUBLIC' ELSE pg_get_userbyid(a.grantee)::text END, a.privilege_type)
  FROM pg_catalog.pg_default_acl d CROSS JOIN LATERAL aclexplode(d.defaclacl) a
 WHERE d.defaclrole = 'postgres'::regrole AND d.defaclobjtype IN ('r', 'S')
   AND (d.defaclnamespace = 0 OR d.defaclnamespace IN (SELECT oid FROM _ours))
   AND a.grantee <> 'postgres'::regrole;

-- A role that is a member of another one has that one's rights as well.
INSERT INTO _actual
SELECT format('member %s of %s', m.member::regrole, m.roleid::regrole)
  FROM pg_catalog.pg_auth_members m
 WHERE m.member NOT IN (SELECT oid FROM _platform_roles);

DO $files_and_jobs$
BEGIN
  IF to_regclass('storage.buckets') IS NOT NULL THEN
    INSERT INTO _actual SELECT 'bucket ' || b.id FROM storage.buckets b;
  END IF;
  -- pg_cron is not everywhere (the replay has none). Where it is, the jobs are exact.
  IF to_regclass('cron.job') IS NOT NULL THEN
    INSERT INTO _expected VALUES
      ('job ops-alarm-check as postgres at */5 * * * *: select ops_private.check_alarms();'),
      ('job ai-gateway-close-open-requests as postgres at */5 * * * *: select ai_gateway_private.close_open_requests();'),
      ('job mcp-end-ended-copies as postgres at * * * * *: select mcp_private.end_ended_copies();'),
      ('job purge-expired-server-records as postgres at 41 * * * *: select public.purge_expired_server_records();'),
      ('job purge-sync-pairing-sessions as postgres at 17 * * * *: select public.purge_sync_pairing_sessions();'),
      ('job redrive-failed-subscription-writes as postgres at */5 * * * *: select public.redrive_failed_subscription_writes();');
    INSERT INTO _actual
    SELECT format('job %s as %s%s at %s: %s', j.jobname, j.username, CASE WHEN j.active THEN '' ELSE ' SWITCHED-OFF' END,
                  j.schedule, btrim(j.command)) FROM cron.job j;
    -- Only where the alarm mail was switched on by hand (docs/MAINTENANCE_TIMES.md).
    INSERT INTO _expected SELECT 'job ops-alarm-send as postgres at 2-57/5 * * * *: select ops_private.call_sender();'
     WHERE EXISTS (SELECT 1 FROM cron.job WHERE jobname = 'ops-alarm-send');
  END IF;
END
$files_and_jobs$;

DO $compare$
DECLARE
  unlisted text;
  gone text;
BEGIN
  IF (SELECT count(*) FROM _actual) < 100 THEN
    RAISE EXCEPTION 'only % objects found: the catalogue was not read', (SELECT count(*) FROM _actual);
  END IF;
  SELECT string_agg(line, E'\n  ' ORDER BY line COLLATE "C") INTO unlisted
    FROM (SELECT line FROM _actual EXCEPT SELECT line FROM _expected) x;
  SELECT string_agg(line, E'\n  ' ORDER BY line COLLATE "C") INTO gone
    FROM (SELECT line FROM _expected EXCEPT SELECT line FROM _actual) x;
  IF unlisted IS NOT NULL OR gone IS NOT NULL THEN
    RAISE EXCEPTION E'rights differ from the list.\nIn the database, not listed:\n  %\nListed, not in the database:\n  %',
      coalesce(unlisted, '-'), coalesce(gone, '-');
  END IF;
END
$compare$;
\echo 'PASS catalogue: every schema, table, view, sequence, column right, function, policy, trigger, bucket and job is listed'

-- The same rights once more, by trying: whatever a role may not do is really
-- refused, by name of the error and not by an empty result. The attempts are
-- drawn from the missing rights: a right that is too wide shows in the list
-- above, not here.
CREATE TEMP TABLE _attempts ON COMMIT DROP AS
SELECT r.role, a.statement
  FROM _roles r
 CROSS JOIN _relations t
 CROSS JOIN LATERAL (VALUES
   ('SELECT',   format('SELECT 1 FROM %s', t.name)),
   ('INSERT',   format('INSERT INTO %s DEFAULT VALUES', t.name)),
   ('UPDATE',   format('UPDATE %s SET %I = DEFAULT', t.name,
                       (SELECT attname FROM pg_catalog.pg_attribute WHERE attrelid = t.oid AND attnum > 0
                           AND NOT attisdropped AND attgenerated = '' ORDER BY attnum LIMIT 1))),
   ('DELETE',   format('DELETE FROM %s', t.name)),
   ('TRUNCATE', format('TRUNCATE %s CASCADE', t.name))) a(privilege, statement)
 WHERE (t.relkind IN ('r', 'p') OR (t.relkind = 'v' AND a.privilege = 'SELECT'))
   AND NOT has_table_privilege(r.role, t.oid, a.privilege)
   AND (a.privilege IN ('DELETE', 'TRUNCATE') OR NOT has_any_column_privilege(r.role, t.oid, a.privilege))
UNION ALL
-- One column at a time where only some are open.
SELECT r.role, format('SELECT %I FROM %s', c.attname, t.name)
  FROM _roles r
 CROSS JOIN _relations t
  JOIN pg_catalog.pg_attribute c ON c.attrelid = t.oid AND c.attnum > 0 AND NOT c.attisdropped
 WHERE t.relkind IN ('r', 'p')
   AND has_any_column_privilege(r.role, t.oid, 'SELECT')
   AND NOT has_column_privilege(r.role, t.oid, c.attnum, 'SELECT')
UNION ALL
SELECT r.role, format('SELECT %s(%s)', f.name,
         (SELECT string_agg('NULL::' || format_type(a.t, NULL), ',' ORDER BY a.pos)
            FROM unnest(f.args) WITH ORDINALITY AS a(t, pos)))
  FROM _roles r CROSS JOIN _functions f
 WHERE f.prokind = 'f' AND NOT has_function_privilege(r.role, f.oid, 'EXECUTE');

DO $attempts$
DECLARE
  as_role text;
  statements text[];
  statement text;
  tried int := 0;
  circle int := 0;
  accepted text[] := '{}';
BEGIN
  FOREACH as_role IN ARRAY ARRAY['anon', 'authenticated', 'service_role'] LOOP
    -- Read before the role changes: it cannot see the temporary tables.
    SELECT array_agg(a.statement ORDER BY a.statement) INTO statements FROM _attempts a WHERE a.role = as_role;
    PERFORM set_config('request.jwt.claims', CASE as_role
      WHEN 'authenticated' THEN '{"sub":"a1070000-0000-4000-8000-000000000001","role":"authenticated"}'
      ELSE format('{"role":"%s"}', as_role) END, true);
    EXECUTE format('SET LOCAL ROLE %I', as_role);
    FOREACH statement IN ARRAY statements LOOP
      BEGIN
        EXECUTE statement;
        accepted := accepted || (as_role || ': ' || statement || ' (accepted)');
      EXCEPTION
        WHEN insufficient_privilege THEN NULL;
        WHEN OTHERS THEN
          -- The household policies refer to each other in a circle, so the
          -- statement ends before rights are looked at (rls_contract.sql,
          -- _excluded). Refused as well; the missing right is in the list.
          IF SQLSTATE = '42P17' AND statement LIKE '%public.household%' THEN
            circle := circle + 1;
          ELSE
            accepted := accepted || (as_role || ': ' || statement || ' (' || SQLERRM || ')');
          END IF;
      END;
      tried := tried + 1;
    END LOOP;
    RESET ROLE;
  END LOOP;
  IF accepted <> '{}' THEN
    RAISE EXCEPTION E'not refused for want of a right:\n  %', array_to_string(accepted, E'\n  ');
  END IF;
  -- Two roles, three tables, read and write: no more may end that way.
  IF circle > 12 THEN RAISE EXCEPTION '% attempts ended in a policy circle, 12 are known', circle; END IF;
  IF tried - circle < 300 THEN RAISE EXCEPTION 'only % attempts were made', tried; END IF;
  RAISE NOTICE '% attempts without a right, all refused (% by the policy circle)', tried, circle;
END
$attempts$;
\echo 'PASS attempts: guest, signed-in account and job role are refused everything they hold no right to'

-- Files. The app keeps none on the server: no bucket, no policy (listed above).
-- So a file that did get there is closed to guest, owner and other account.
DO $files$
DECLARE
  a constant uuid := 'a1070000-0000-4000-8000-000000000001';
  b constant uuid := 'a1070000-0000-4000-8000-000000000002';
  who record;
  statement text;
  n bigint;
BEGIN
  IF to_regclass('storage.objects') IS NULL OR to_regclass('storage.buckets') IS NULL THEN
    RAISE NOTICE 'no file storage in this database; file attempts run in the replay';
    RETURN;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_catalog.pg_class
              WHERE oid IN ('storage.objects'::regclass, 'storage.buckets'::regclass) AND NOT relrowsecurity) THEN
    -- With the file service switched off the database image only has a first
    -- draft of these tables; the service's own steps close them.
    IF to_regclass('storage.s3_multipart_uploads') IS NULL THEN
      RAISE NOTICE 'the file service is off in this database; file attempts run in the replay';
      RETURN;
    END IF;
    RAISE EXCEPTION 'row security is off on the file tables';
  END IF;
  INSERT INTO storage.buckets (id, name) VALUES ('l2-107', 'l2-107');
  INSERT INTO storage.objects (bucket_id, name) VALUES ('l2-107', a || '/a.txt'), ('l2-107', b || '/b.txt');
  FOR who IN SELECT * FROM (VALUES ('anon', NULL::uuid), ('authenticated', a), ('authenticated', b)) v(role, id) LOOP
    PERFORM set_config('request.jwt.claims',
      jsonb_strip_nulls(jsonb_build_object('role', who.role, 'sub', who.id))::text, true);
    EXECUTE format('SET LOCAL ROLE %I', who.role);
    FOREACH statement IN ARRAY ARRAY[
      'SELECT 1 FROM storage.buckets',
      'SELECT 1 FROM storage.objects',
      'UPDATE storage.objects SET name = ''taken''',
      'DELETE FROM storage.objects',
      format('INSERT INTO storage.objects (bucket_id, name) VALUES (''l2-107'', ''%s/new.txt'')', coalesce(who.id, a)),
      'INSERT INTO storage.buckets (id, name) VALUES (''l2-107-new'', ''l2-107-new'')'] LOOP
      -- The platform may refuse a direct DELETE of files to everyone; what
      -- proves the closed door there is the list above (no file policy).
      BEGIN
        EXECUTE statement;
        GET DIAGNOSTICS n = ROW_COUNT;
      EXCEPTION WHEN insufficient_privilege THEN n := 0;
      END;
      IF n <> 0 THEN RAISE EXCEPTION 'file access as % % accepted: %', who.role, who.id, statement; END IF;
    END LOOP;
    RESET ROLE;
  END LOOP;
  IF (SELECT count(*) FROM storage.objects WHERE bucket_id = 'l2-107' AND name IN (a || '/a.txt', b || '/b.txt')) <> 2 THEN
    RAISE EXCEPTION 'the files did not survive the attempts';
  END IF;
END
$files$;
\echo 'PASS files: no bucket, no file policy, nothing to read or write for guest or account'

ROLLBACK;
