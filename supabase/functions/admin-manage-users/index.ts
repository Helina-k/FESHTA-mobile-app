import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.0";

serve(async (req) => {
  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing authorization" }), {
        status: 401,
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    // Verify caller is an active admin
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
      error: userError,
    } = await userClient.auth.getUser();
    if (userError || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
      });
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { data: roleRow } = await adminClient
      .from("user_roles")
      .select("role")
      .eq("user_id", user.id)
      .eq("role", "admin")
      .maybeSingle();

    if (!roleRow) {
      return new Response(JSON.stringify({ error: "Forbidden: Admin only" }), {
        status: 403,
      });
    }

    const body = await req.json();
    const { action } = body;

    if (action === "create_staff") {
      const { email, password, full_name, phone, department } = body;
      const { data: created, error: createErr } =
        await adminClient.auth.admin.createUser({
          email,
          password,
          email_confirm: true,
          user_metadata: { full_name, phone },
        });
      if (createErr) throw createErr;

      await adminClient
        .from("profiles")
        .update({ department })
        .eq("id", created.user.id);

      await adminClient
        .from("user_roles")
        .update({ role: "operations", assigned_by: user.id })
        .eq("user_id", created.user.id);

      return new Response(JSON.stringify({ user: created.user }), {
        status: 200,
      });
    }

    if (action === "set_status") {
      const { target_user_id, status, reason } = body;
      const { data: existing } = await adminClient
        .from("profiles")
        .select("status")
        .eq("id", target_user_id)
        .single();

      await adminClient
        .from("profiles")
        .update({ status })
        .eq("id", target_user_id);

      await adminClient.from("account_status_history").insert({
        user_id: target_user_id,
        previous_status: existing?.status,
        new_status: status,
        changed_by: user.id,
        reason,
      });

      return new Response(JSON.stringify({ ok: true }), { status: 200 });
    }

    return new Response(JSON.stringify({ error: "Unknown action" }), {
      status: 400,
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 500,
    });
  }
});
