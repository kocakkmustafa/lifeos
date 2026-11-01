// Run without Deno permissions. This prints synthetic requests; never sends one.
import { buildAcceptancePlan } from "../supabase/functions/ai-gateway/acceptance_plan.ts";
console.log(JSON.stringify(buildAcceptancePlan(), null, 2));
