// @spec CRM-006 (docs/BACKLOG.md) — types TypeScript dérivés du schéma
// @spec docs/SPEC-types.md §3 (source), §5 (fichier), §6 (garde anti-dérive)
// @spec docs/SCHEMA.md §1 (socle d'identité) ; docs/DAT.md §3.1 (webapp)
//
// FICHIER GÉNÉRÉ — NE PAS ÉDITER À LA MAIN.
// Régénérer : npm run types:generate    Vérifier : npm run types:check
//
// Source : le schéma de la base de développement réellement migrée, lu par
// supabase/postgres-meta. Une contrainte CHECK ne survit pas à la génération : le vocabulaire
// des rôles et des accès n'est tenu que par la base (docs/SPEC-types.md §7).

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  public: {
    Tables: {
      admission_refusals: {
        Row: {
          email: string
          first_refused_at: string
          last_refused_at: string
          refusal_count: number
          refusal_reason: string
          workspace_id: string
        }
        Insert: {
          email: string
          first_refused_at?: string
          last_refused_at?: string
          refusal_count?: number
          refusal_reason: string
          workspace_id: string
        }
        Update: {
          email?: string
          first_refused_at?: string
          last_refused_at?: string
          refusal_count?: number
          refusal_reason?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "admission_refusals_invitation_fkey"
            columns: ["workspace_id", "email"]
            isOneToOne: true
            referencedRelation: "workspace_invitations"
            referencedColumns: ["workspace_id", "email"]
          },
        ]
      }
      ai_suggestion_revisions: {
        Row: {
          created_at: string
          created_by: string | null
          defects: Json
          duration_ms: number | null
          id: string
          input_tokens: number | null
          instruction: string | null
          model: string | null
          number: number
          origin: string
          output_tokens: number | null
          proposal: Json
          suggestion_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          defects?: Json
          duration_ms?: number | null
          id?: string
          input_tokens?: number | null
          instruction?: string | null
          model?: string | null
          number: number
          origin: string
          output_tokens?: number | null
          proposal: Json
          suggestion_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          defects?: Json
          duration_ms?: number | null
          id?: string
          input_tokens?: number | null
          instruction?: string | null
          model?: string | null
          number?: number
          origin?: string
          output_tokens?: number | null
          proposal?: Json
          suggestion_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "ai_suggestion_revisions_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ai_suggestion_revisions_suggestion_fkey"
            columns: ["suggestion_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "ai_suggestions"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      ai_suggestions: {
        Row: {
          created_at: string
          created_by: string | null
          created_workflow_id: string | null
          decided_at: string | null
          decided_by: string | null
          generating_since: string | null
          id: string
          initial_fingerprint: string | null
          last_error: string | null
          request: string
          rollback_version_id: string | null
          scope: string
          status: string
          workflow_id: string | null
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          created_workflow_id?: string | null
          decided_at?: string | null
          decided_by?: string | null
          generating_since?: string | null
          id?: string
          initial_fingerprint?: string | null
          last_error?: string | null
          request: string
          rollback_version_id?: string | null
          scope: string
          status?: string
          workflow_id?: string | null
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          created_workflow_id?: string | null
          decided_at?: string | null
          decided_by?: string | null
          generating_since?: string | null
          id?: string
          initial_fingerprint?: string | null
          last_error?: string | null
          request?: string
          rollback_version_id?: string | null
          scope?: string
          status?: string
          workflow_id?: string | null
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "ai_suggestions_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ai_suggestions_created_workflow_id_fkey"
            columns: ["created_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id"]
          },
          {
            foreignKeyName: "ai_suggestions_created_workflow_id_fkey"
            columns: ["created_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id"]
          },
          {
            foreignKeyName: "ai_suggestions_created_workflow_id_fkey"
            columns: ["created_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ai_suggestions_decided_by_fkey"
            columns: ["decided_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ai_suggestions_rollback_version_id_fkey"
            columns: ["rollback_version_id"]
            isOneToOne: false
            referencedRelation: "workflow_versions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ai_suggestions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "ai_suggestions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "ai_suggestions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "ai_suggestions_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      audit_log: {
        Row: {
          action: string
          actor_id: string | null
          details: Json
          entity_id: string | null
          entity_label: string | null
          entity_type: string
          family: string
          id: number
          occurred_at: string
          workspace_id: string
        }
        Insert: {
          action: string
          actor_id?: string | null
          details?: Json
          entity_id?: string | null
          entity_label?: string | null
          entity_type: string
          family: string
          id?: never
          occurred_at?: string
          workspace_id: string
        }
        Update: {
          action?: string
          actor_id?: string | null
          details?: Json
          entity_id?: string | null
          entity_label?: string | null
          entity_type?: string
          family?: string
          id?: never
          occurred_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "audit_log_actor_id_fkey"
            columns: ["actor_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      budget_occurrences: {
        Row: {
          budget_id: string
          closed_at: string | null
          created_at: string
          id: string
          label: string
          period_end: string | null
          period_start: string | null
          planned_amount: number | null
          updated_at: string
        }
        Insert: {
          budget_id: string
          closed_at?: string | null
          created_at?: string
          id?: string
          label: string
          period_end?: string | null
          period_start?: string | null
          planned_amount?: number | null
          updated_at?: string
        }
        Update: {
          budget_id?: string
          closed_at?: string | null
          created_at?: string
          id?: string
          label?: string
          period_end?: string | null
          period_start?: string | null
          planned_amount?: number | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "budget_occurrences_budget_id_fkey"
            columns: ["budget_id"]
            isOneToOne: false
            referencedRelation: "budgets"
            referencedColumns: ["id"]
          },
        ]
      }
      budgets: {
        Row: {
          closed_at: string | null
          created_at: string
          created_by: string | null
          currency: string
          id: string
          is_recurrent: boolean
          name: string
          planned_amount: number | null
          position: number
          stale_after_days: number | null
          track_id: string
          updated_at: string
        }
        Insert: {
          closed_at?: string | null
          created_at?: string
          created_by?: string | null
          currency?: string
          id?: string
          is_recurrent?: boolean
          name: string
          planned_amount?: number | null
          position: number
          stale_after_days?: number | null
          track_id: string
          updated_at?: string
        }
        Update: {
          closed_at?: string | null
          created_at?: string
          created_by?: string | null
          currency?: string
          id?: string
          is_recurrent?: boolean
          name?: string
          planned_amount?: number | null
          position?: number
          stale_after_days?: number | null
          track_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "budgets_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "budgets_track_id_fkey"
            columns: ["track_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id"]
          },
        ]
      }
      card_activities: {
        Row: {
          author_id: string | null
          body: string | null
          card_id: string
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          duration_minutes: number | null
          edited_at: string | null
          id: string
          occurred_at: string
          subject: string
          type: string
          workspace_id: string
        }
        Insert: {
          author_id?: string | null
          body?: string | null
          card_id: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          duration_minutes?: number | null
          edited_at?: string | null
          id?: string
          occurred_at: string
          subject: string
          type: string
          workspace_id: string
        }
        Update: {
          author_id?: string | null
          body?: string | null
          card_id?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          duration_minutes?: number | null
          edited_at?: string | null
          id?: string
          occurred_at?: string
          subject?: string
          type?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_activities_author_id_fkey"
            columns: ["author_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_activities_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_activities_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_activities_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      card_activity_participants: {
        Row: {
          activity_id: string
          contact_id: string | null
          profile_id: string | null
        }
        Insert: {
          activity_id: string
          contact_id?: string | null
          profile_id?: string | null
        }
        Update: {
          activity_id?: string
          contact_id?: string | null
          profile_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "card_activity_participants_activity_id_fkey"
            columns: ["activity_id"]
            isOneToOne: false
            referencedRelation: "card_activities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_activity_participants_contact_id_fkey"
            columns: ["contact_id"]
            isOneToOne: false
            referencedRelation: "contacts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_activity_participants_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_address_aliases: {
        Row: {
          card_id: string
          created_at: string
          email_local_part: string
          workspace_id: string
        }
        Insert: {
          card_id: string
          created_at?: string
          email_local_part: string
          workspace_id: string
        }
        Update: {
          card_id?: string
          created_at?: string
          email_local_part?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_address_aliases_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_address_aliases_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      card_checklist_items: {
        Row: {
          card_id: string
          checked: boolean
          checked_at: string | null
          checked_by: string | null
          created_at: string
          created_by: string | null
          id: string
          label: string
          placement_id: string | null
          position: number
          step_item_id: string | null
          updated_at: string
          workspace_id: string
        }
        Insert: {
          card_id: string
          checked?: boolean
          checked_at?: string | null
          checked_by?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          label: string
          placement_id?: string | null
          position?: number
          step_item_id?: string | null
          updated_at?: string
          workspace_id: string
        }
        Update: {
          card_id?: string
          checked?: boolean
          checked_at?: string | null
          checked_by?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string
          placement_id?: string | null
          position?: number
          step_item_id?: string | null
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_checklist_items_card_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_checklist_items_checked_by_fkey"
            columns: ["checked_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_checklist_items_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_checklist_items_placement_id_fkey"
            columns: ["placement_id"]
            isOneToOne: false
            referencedRelation: "card_placements"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_checklist_items_step_item_id_fkey"
            columns: ["step_item_id"]
            isOneToOne: false
            referencedRelation: "workflow_step_checklist_items"
            referencedColumns: ["id"]
          },
        ]
      }
      card_comment_mentions: {
        Row: {
          comment_id: string
          created_at: string
          profile_id: string
          workspace_id: string
        }
        Insert: {
          comment_id: string
          created_at?: string
          profile_id: string
          workspace_id: string
        }
        Update: {
          comment_id?: string
          created_at?: string
          profile_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_comment_mentions_comment_id_workspace_id_fkey"
            columns: ["comment_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "card_comments"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_comment_mentions_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_comment_mentions_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      card_comments: {
        Row: {
          author_id: string | null
          body: string
          card_id: string
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          edited_at: string | null
          id: string
          workspace_id: string
        }
        Insert: {
          author_id?: string | null
          body: string
          card_id: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          edited_at?: string | null
          id?: string
          workspace_id: string
        }
        Update: {
          author_id?: string | null
          body?: string
          card_id?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          edited_at?: string | null
          id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_comments_author_id_fkey"
            columns: ["author_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_comments_card_id_workspace_id_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_comments_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_common_field_values: {
        Row: {
          card_id: string
          created_at: string
          field_id: string
          updated_at: string
          updated_by: string | null
          value: Json | null
          value_date: string | null
          value_search: string | null
          value_timestamp: string | null
          value_tsv: unknown
          workspace_id: string
        }
        Insert: {
          card_id: string
          created_at?: string
          field_id: string
          updated_at?: string
          updated_by?: string | null
          value?: Json | null
          value_date?: string | null
          value_search?: string | null
          value_timestamp?: string | null
          value_tsv?: unknown
          workspace_id: string
        }
        Update: {
          card_id?: string
          created_at?: string
          field_id?: string
          updated_at?: string
          updated_by?: string | null
          value?: Json | null
          value_date?: string | null
          value_search?: string | null
          value_timestamp?: string | null
          value_tsv?: unknown
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_common_field_values_card_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_common_field_values_field_fkey"
            columns: ["field_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "card_common_fields"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_common_field_values_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_common_fields: {
        Row: {
          archived_at: string | null
          created_at: string
          help_text: string | null
          id: string
          is_listed: boolean
          key: string
          label: string
          options: Json
          position: number
          type: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          created_at?: string
          help_text?: string | null
          id?: string
          is_listed?: boolean
          key: string
          label: string
          options?: Json
          position: number
          type: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          created_at?: string
          help_text?: string | null
          id?: string
          is_listed?: boolean
          key?: string
          label?: string
          options?: Json
          position?: number
          type?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_common_fields_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      card_contacts: {
        Row: {
          card_id: string
          contact_id: string
          created_at: string
          role: string | null
          workspace_id: string
        }
        Insert: {
          card_id: string
          contact_id: string
          created_at?: string
          role?: string | null
          workspace_id: string
        }
        Update: {
          card_id?: string
          contact_id?: string
          created_at?: string
          role?: string | null
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_contacts_card_id_workspace_id_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_contacts_contact_id_workspace_id_fkey"
            columns: ["contact_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "contacts"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      card_cost_actuals: {
        Row: {
          amount: number
          card_cost_id: string
          created_at: string
          created_by: string | null
          id: string
          label: string | null
          spent_on: string
          updated_at: string
        }
        Insert: {
          amount: number
          card_cost_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string | null
          spent_on?: string
          updated_at?: string
        }
        Update: {
          amount?: number
          card_cost_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string | null
          spent_on?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_cost_actuals_card_cost_id_fkey"
            columns: ["card_cost_id"]
            isOneToOne: false
            referencedRelation: "card_costs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_cost_actuals_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_costs: {
        Row: {
          actual_cost: number | null
          budget_id: string
          card_id: string
          created_at: string
          created_by: string | null
          estimated_cost: number
          id: string
          label: string
          occurrence_id: string | null
          settled_at: string | null
          settled_by: string | null
          updated_at: string
        }
        Insert: {
          actual_cost?: number | null
          budget_id: string
          card_id: string
          created_at?: string
          created_by?: string | null
          estimated_cost: number
          id?: string
          label: string
          occurrence_id?: string | null
          settled_at?: string | null
          settled_by?: string | null
          updated_at?: string
        }
        Update: {
          actual_cost?: number | null
          budget_id?: string
          card_id?: string
          created_at?: string
          created_by?: string | null
          estimated_cost?: number
          id?: string
          label?: string
          occurrence_id?: string | null
          settled_at?: string | null
          settled_by?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_costs_budget_id_fkey"
            columns: ["budget_id"]
            isOneToOne: false
            referencedRelation: "budgets"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_costs_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_costs_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_costs_occurrence_id_fkey"
            columns: ["occurrence_id"]
            isOneToOne: false
            referencedRelation: "budget_occurrences"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_costs_settled_by_fkey"
            columns: ["settled_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_events: {
        Row: {
          actor_id: string | null
          card_id: string
          created_at: string
          id: string
          payload: Json
          placement_id: string | null
          type: string
          workspace_id: string
        }
        Insert: {
          actor_id?: string | null
          card_id: string
          created_at?: string
          id?: string
          payload?: Json
          placement_id?: string | null
          type: string
          workspace_id: string
        }
        Update: {
          actor_id?: string | null
          card_id?: string
          created_at?: string
          id?: string
          payload?: Json
          placement_id?: string | null
          type?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_events_actor_id_fkey"
            columns: ["actor_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_events_card_id_workspace_id_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      card_field_values: {
        Row: {
          card_id: string
          created_at: string
          field_id: string
          placement_id: string
          updated_at: string
          updated_by: string | null
          value: Json | null
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          card_id: string
          created_at?: string
          field_id: string
          placement_id: string
          updated_at?: string
          updated_by?: string | null
          value?: Json | null
          workflow_id: string
          workspace_id: string
        }
        Update: {
          card_id?: string
          created_at?: string
          field_id?: string
          placement_id?: string
          updated_at?: string
          updated_by?: string | null
          value?: Json | null
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_field_values_field_id_workflow_id_fkey"
            columns: ["field_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "form_fields"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "card_field_values_placement_card_fk"
            columns: ["placement_id", "card_id"]
            isOneToOne: false
            referencedRelation: "card_placements"
            referencedColumns: ["id", "card_id"]
          },
          {
            foreignKeyName: "card_field_values_placement_workflow_fk"
            columns: ["placement_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "card_placements"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "card_field_values_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_field_values_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "card_field_values_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "card_field_values_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      card_labels: {
        Row: {
          card_id: string
          created_at: string
          created_by: string | null
          label_id: string
          workspace_id: string
        }
        Insert: {
          card_id: string
          created_at?: string
          created_by?: string | null
          label_id: string
          workspace_id: string
        }
        Update: {
          card_id?: string
          created_at?: string
          created_by?: string | null
          label_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_labels_card_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_labels_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_labels_label_fkey"
            columns: ["label_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "labels"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      card_placements: {
        Row: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
          health_commercial: Json | null
          health_momentum: Json | null
        }
        Insert: {
          amount?: number | null
          archived_at?: string | null
          card_id: string
          channel_id: string
          created_at?: string
          created_by?: string | null
          current_step_id: string
          entered_step_at?: string
          health_score?: number | null
          id?: string
          next_action?: string | null
          next_action_at?: string | null
          owner_id?: string | null
          position: number
          probability_override?: number | null
          snoozed_until?: string | null
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          amount?: number | null
          archived_at?: string | null
          card_id?: string
          channel_id?: string
          created_at?: string
          created_by?: string | null
          current_step_id?: string
          entered_step_at?: string
          health_score?: number | null
          id?: string
          next_action?: string | null
          next_action_at?: string | null
          owner_id?: string | null
          position?: number
          probability_override?: number | null
          snoozed_until?: string | null
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_placements_card_fk"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_placements_channel_fk"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_placements_channel_workflow_fk"
            columns: ["channel_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "card_placements_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_placements_owner_id_fkey"
            columns: ["owner_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_placements_step_fk"
            columns: ["current_step_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_steps"
            referencedColumns: ["id", "workflow_id"]
          },
        ]
      }
      card_revenue_actuals: {
        Row: {
          amount: number
          card_revenue_id: string
          created_at: string
          created_by: string | null
          id: string
          label: string | null
          received_on: string
          updated_at: string
        }
        Insert: {
          amount: number
          card_revenue_id: string
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string | null
          received_on?: string
          updated_at?: string
        }
        Update: {
          amount?: number
          card_revenue_id?: string
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string | null
          received_on?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_revenue_actuals_card_revenue_id_fkey"
            columns: ["card_revenue_id"]
            isOneToOne: false
            referencedRelation: "card_revenues"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_revenue_actuals_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_revenues: {
        Row: {
          actual_amount: number | null
          card_id: string
          created_at: string
          created_by: string | null
          estimated_amount: number
          id: string
          label: string
          position: number
          settled_at: string | null
          settled_by: string | null
          updated_at: string
        }
        Insert: {
          actual_amount?: number | null
          card_id: string
          created_at?: string
          created_by?: string | null
          estimated_amount: number
          id?: string
          label: string
          position: number
          settled_at?: string | null
          settled_by?: string | null
          updated_at?: string
        }
        Update: {
          actual_amount?: number | null
          card_id?: string
          created_at?: string
          created_by?: string | null
          estimated_amount?: number
          id?: string
          label?: string
          position?: number
          settled_at?: string | null
          settled_by?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_revenues_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_revenues_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_revenues_settled_by_fkey"
            columns: ["settled_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      card_sequence_enrollments: {
        Row: {
          armed_at: string
          armed_by: string | null
          card_id: string
          closed_at: string | null
          closed_reason: string | null
          created_at: string
          id: string
          identity_id: string
          last_position: number | null
          last_sent_at: string | null
          placement_id: string
          sequence_id: string
          status: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          armed_at?: string
          armed_by?: string | null
          card_id: string
          closed_at?: string | null
          closed_reason?: string | null
          created_at?: string
          id?: string
          identity_id: string
          last_position?: number | null
          last_sent_at?: string | null
          placement_id: string
          sequence_id: string
          status?: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          armed_at?: string
          armed_by?: string | null
          card_id?: string
          closed_at?: string | null
          closed_reason?: string | null
          created_at?: string
          id?: string
          identity_id?: string
          last_position?: number | null
          last_sent_at?: string | null
          placement_id?: string
          sequence_id?: string
          status?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_sequence_enrollments_armed_by_fk"
            columns: ["armed_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_sequence_enrollments_card_fk"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_sequence_enrollments_identity_fk"
            columns: ["identity_id"]
            isOneToOne: false
            referencedRelation: "mail_outbound_identities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_sequence_enrollments_placement_fk"
            columns: ["placement_id", "card_id"]
            isOneToOne: false
            referencedRelation: "card_placements"
            referencedColumns: ["id", "card_id"]
          },
          {
            foreignKeyName: "card_sequence_enrollments_sequence_fk"
            columns: ["sequence_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "mail_sequences"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_sequence_enrollments_workspace_fk"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      card_templates: {
        Row: {
          amount: number | null
          archived_at: string | null
          checklist: Json
          created_at: string
          created_by: string | null
          currency: string
          description: string | null
          field_values: Json
          id: string
          name: string
          title: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          amount?: number | null
          archived_at?: string | null
          checklist?: Json
          created_at?: string
          created_by?: string | null
          currency?: string
          description?: string | null
          field_values?: Json
          id?: string
          name: string
          title?: string | null
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          amount?: number | null
          archived_at?: string | null
          checklist?: Json
          created_at?: string
          created_by?: string | null
          currency?: string
          description?: string | null
          field_values?: Json
          id?: string
          name?: string
          title?: string | null
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "card_templates_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "card_templates_workflow_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "card_templates_workflow_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "card_templates_workflow_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "card_templates_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      cards: {
        Row: {
          created_at: string
          created_by: string | null
          currency: string
          deleted_at: string | null
          deleted_by: string | null
          description: string | null
          email_local_part: string
          id: string
          search_tsv: unknown
          title: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          currency?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          email_local_part: string
          id?: string
          search_tsv?: unknown
          title: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          currency?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          email_local_part?: string
          id?: string
          search_tsv?: unknown
          title?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "cards_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "cards_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "cards_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      channel_lanes: {
        Row: {
          channel_id: string
          collapsed: boolean
          lane_id: string
          position: number
          workspace_id: string
        }
        Insert: {
          channel_id: string
          collapsed?: boolean
          lane_id: string
          position: number
          workspace_id: string
        }
        Update: {
          channel_id?: string
          collapsed?: boolean
          lane_id?: string
          position?: number
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "channel_lanes_channel_fkey"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "channel_lanes_lane_id_fkey"
            columns: ["lane_id"]
            isOneToOne: false
            referencedRelation: "lanes"
            referencedColumns: ["id"]
          },
        ]
      }
      channel_members: {
        Row: {
          access: string
          channel_id: string
          created_at: string
          user_id: string
        }
        Insert: {
          access: string
          channel_id: string
          created_at?: string
          user_id: string
        }
        Update: {
          access?: string
          channel_id?: string
          created_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "channel_members_channel_id_fkey"
            columns: ["channel_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "channel_members_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      channels: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          description: string | null
          id: string
          name: string
          position: number
          slug: string
          track_id: string
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          id?: string
          name: string
          position: number
          slug: string
          track_id: string
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          id?: string
          name?: string
          position?: number
          slug?: string
          track_id?: string
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "channels_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "channels_track_id_workspace_id_fkey"
            columns: ["track_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "channels_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "channels_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "channels_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "channels_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      connector_instructions: {
        Row: {
          base: string | null
          base_published_at: string | null
          body: string
          id: boolean
          updated_at: string | null
          updated_by: string | null
        }
        Insert: {
          base?: string | null
          base_published_at?: string | null
          body?: string
          id?: boolean
          updated_at?: string | null
          updated_by?: string | null
        }
        Update: {
          base?: string | null
          base_published_at?: string | null
          body?: string
          id?: boolean
          updated_at?: string | null
          updated_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "connector_instructions_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      contacts: {
        Row: {
          anonymized_at: string | null
          created_at: string
          email: string | null
          full_name: string
          id: string
          organization_id: string | null
          phone: string | null
          role_title: string | null
          source: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          anonymized_at?: string | null
          created_at?: string
          email?: string | null
          full_name: string
          id?: string
          organization_id?: string | null
          phone?: string | null
          role_title?: string | null
          source?: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          anonymized_at?: string | null
          created_at?: string
          email?: string | null
          full_name?: string
          id?: string
          organization_id?: string | null
          phone?: string | null
          role_title?: string | null
          source?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "contacts_organization_id_workspace_id_fkey"
            columns: ["organization_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organizations"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "contacts_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      digest_runs: {
        Row: {
          created_at: string
          day: string
          outbox_id: string | null
          profile_id: string
          status: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          day: string
          outbox_id?: string | null
          profile_id: string
          status: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          day?: string
          outbox_id?: string | null
          profile_id?: string
          status?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "digest_runs_outbox_id_fkey"
            columns: ["outbox_id"]
            isOneToOne: false
            referencedRelation: "mail_outbox"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "digest_runs_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "digest_runs_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      digest_subscriptions: {
        Row: {
          profile_id: string
          subscribed_at: string
          workspace_id: string
        }
        Insert: {
          profile_id?: string
          subscribed_at?: string
          workspace_id: string
        }
        Update: {
          profile_id?: string
          subscribed_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "digest_subscriptions_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "digest_subscriptions_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      form_field_rules: {
        Row: {
          created_at: string
          field_id: string
          step_id: string
          updated_at: string
          visibility: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          field_id: string
          step_id: string
          updated_at?: string
          visibility: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          field_id?: string
          step_id?: string
          updated_at?: string
          visibility?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "form_field_rules_field_id_workflow_id_fkey"
            columns: ["field_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "form_fields"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "form_field_rules_step_id_workflow_id_fkey"
            columns: ["step_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_steps"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "form_field_rules_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "form_field_rules_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "form_field_rules_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      form_fields: {
        Row: {
          archived_at: string | null
          created_at: string
          help_text: string | null
          id: string
          key: string
          label: string
          options: Json
          position: number
          type: string
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          created_at?: string
          help_text?: string | null
          id?: string
          key: string
          label: string
          options?: Json
          position: number
          type: string
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          created_at?: string
          help_text?: string | null
          id?: string
          key?: string
          label?: string
          options?: Json
          position?: number
          type?: string
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "form_fields_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "form_fields_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "form_fields_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      goal_blocks: {
        Row: {
          board_id: string
          body: string | null
          channel_id: string | null
          color: string
          created_at: string
          created_by: string | null
          fill_percent: number
          height: number
          id: string
          pos_x: number
          pos_y: number
          title: string
          updated_at: string
          width: number
        }
        Insert: {
          board_id: string
          body?: string | null
          channel_id?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          fill_percent?: number
          height: number
          id?: string
          pos_x: number
          pos_y: number
          title: string
          updated_at?: string
          width: number
        }
        Update: {
          board_id?: string
          body?: string | null
          channel_id?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          fill_percent?: number
          height?: number
          id?: string
          pos_x?: number
          pos_y?: number
          title?: string
          updated_at?: string
          width?: number
        }
        Relationships: [
          {
            foreignKeyName: "goal_blocks_board_id_fkey"
            columns: ["board_id"]
            isOneToOne: false
            referencedRelation: "goal_boards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goal_blocks_channel_id_fkey"
            columns: ["channel_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goal_blocks_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      goal_boards: {
        Row: {
          archived_at: string | null
          created_at: string
          created_by: string | null
          description: string | null
          id: string
          name: string
          position: number
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          created_at?: string
          created_by?: string | null
          description?: string | null
          id?: string
          name: string
          position: number
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          created_at?: string
          created_by?: string | null
          description?: string | null
          id?: string
          name?: string
          position?: number
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "goal_boards_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goal_boards_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      goal_links: {
        Row: {
          board_id: string
          created_at: string
          direction: string
          id: string
          label: string | null
          source_block_id: string
          target_block_id: string
          updated_at: string
        }
        Insert: {
          board_id: string
          created_at?: string
          direction?: string
          id?: string
          label?: string | null
          source_block_id: string
          target_block_id: string
          updated_at?: string
        }
        Update: {
          board_id?: string
          created_at?: string
          direction?: string
          id?: string
          label?: string | null
          source_block_id?: string
          target_block_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "goal_links_board_id_fkey"
            columns: ["board_id"]
            isOneToOne: false
            referencedRelation: "goal_boards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goal_links_source_block_id_fkey"
            columns: ["source_block_id"]
            isOneToOne: false
            referencedRelation: "goal_blocks"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "goal_links_target_block_id_fkey"
            columns: ["target_block_id"]
            isOneToOne: false
            referencedRelation: "goal_blocks"
            referencedColumns: ["id"]
          },
        ]
      }
      labels: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          created_by: string | null
          id: string
          name: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          id?: string
          name: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          id?: string
          name?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "labels_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "labels_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      lane_members: {
        Row: {
          created_at: string
          created_by: string | null
          lane_id: string
          placement_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          lane_id: string
          placement_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          lane_id?: string
          placement_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "lane_members_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lane_members_lane_id_fkey"
            columns: ["lane_id"]
            isOneToOne: false
            referencedRelation: "lanes"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lane_members_placement_id_fkey"
            columns: ["placement_id"]
            isOneToOne: false
            referencedRelation: "card_placements"
            referencedColumns: ["id"]
          },
        ]
      }
      lanes: {
        Row: {
          channel_id: string | null
          created_at: string
          created_by: string | null
          id: string
          kind: string
          name: string
          rule: Json | null
          scope: string
          track_id: string | null
          updated_at: string
          workspace_id: string
        }
        Insert: {
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          kind: string
          name: string
          rule?: Json | null
          scope: string
          track_id?: string | null
          updated_at?: string
          workspace_id: string
        }
        Update: {
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          kind?: string
          name?: string
          rule?: Json | null
          scope?: string
          track_id?: string | null
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "lanes_channel_fkey"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "lanes_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lanes_track_fkey"
            columns: ["track_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "lanes_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_attachment_risk_acknowledgments: {
        Row: {
          acknowledged_at: string
          attachment_id: string
          user_id: string
        }
        Insert: {
          acknowledged_at?: string
          attachment_id: string
          user_id: string
        }
        Update: {
          acknowledged_at?: string
          attachment_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_attachment_risk_acknowledgments_attachment_id_fkey"
            columns: ["attachment_id"]
            isOneToOne: false
            referencedRelation: "mail_attachments"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_attachment_risk_acknowledgments_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_attachments: {
        Row: {
          av_checked_at: string | null
          av_skip_reason: string | null
          av_status: string
          card_id: string | null
          content_id: string | null
          created_at: string
          extracted_text: string | null
          filename: string
          id: string
          message_id: string
          mime_type: string
          original_name: string | null
          sha256: string
          size_bytes: number
          storage_path: string
          text_attempts: number
          text_claimed_at: string | null
          text_status: string | null
          text_truncated: boolean
        }
        Insert: {
          av_checked_at?: string | null
          av_skip_reason?: string | null
          av_status?: string
          card_id?: string | null
          content_id?: string | null
          created_at?: string
          extracted_text?: string | null
          filename: string
          id?: string
          message_id: string
          mime_type: string
          original_name?: string | null
          sha256: string
          size_bytes: number
          storage_path: string
          text_attempts?: number
          text_claimed_at?: string | null
          text_status?: string | null
          text_truncated?: boolean
        }
        Update: {
          av_checked_at?: string | null
          av_skip_reason?: string | null
          av_status?: string
          card_id?: string | null
          content_id?: string | null
          created_at?: string
          extracted_text?: string | null
          filename?: string
          id?: string
          message_id?: string
          mime_type?: string
          original_name?: string | null
          sha256?: string
          size_bytes?: number
          storage_path?: string
          text_attempts?: number
          text_claimed_at?: string | null
          text_status?: string | null
          text_truncated?: boolean
        }
        Relationships: [
          {
            foreignKeyName: "mail_attachments_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_attachments_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_blocked_senders: {
        Row: {
          address: string
          blocked_by: string | null
          created_at: string
          workspace_id: string
        }
        Insert: {
          address: string
          blocked_by?: string | null
          created_at?: string
          workspace_id: string
        }
        Update: {
          address?: string
          blocked_by?: string | null
          created_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_blocked_senders_blocked_by_fkey"
            columns: ["blocked_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_blocked_senders_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_drafts: {
        Row: {
          attachments: Json
          bcc_addrs: string[]
          body_text: string
          card_id: string
          cc_addrs: string[]
          created_at: string
          created_by: string
          discarded_at: string | null
          id: string
          identity_id: string | null
          in_reply_to_message_id: string | null
          origin: string
          outbox_id: string | null
          sent_at: string | null
          status: string
          subject: string
          to_addrs: string[]
          updated_at: string
          workspace_id: string
        }
        Insert: {
          attachments?: Json
          bcc_addrs?: string[]
          body_text: string
          card_id: string
          cc_addrs?: string[]
          created_at?: string
          created_by: string
          discarded_at?: string | null
          id?: string
          identity_id?: string | null
          in_reply_to_message_id?: string | null
          origin: string
          outbox_id?: string | null
          sent_at?: string | null
          status?: string
          subject?: string
          to_addrs: string[]
          updated_at?: string
          workspace_id: string
        }
        Update: {
          attachments?: Json
          bcc_addrs?: string[]
          body_text?: string
          card_id?: string
          cc_addrs?: string[]
          created_at?: string
          created_by?: string
          discarded_at?: string | null
          id?: string
          identity_id?: string | null
          in_reply_to_message_id?: string | null
          origin?: string
          outbox_id?: string | null
          sent_at?: string | null
          status?: string
          subject?: string
          to_addrs?: string[]
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_drafts_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_drafts_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_drafts_identity_id_fkey"
            columns: ["identity_id"]
            isOneToOne: false
            referencedRelation: "mail_outbound_identities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_drafts_in_reply_to_message_id_fkey"
            columns: ["in_reply_to_message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_drafts_outbox_id_fkey"
            columns: ["outbox_id"]
            isOneToOne: false
            referencedRelation: "mail_outbox"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_drafts_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_folder_map: {
        Row: {
          account_id: string
          actual_path: string
          created_at: string
          entity_id: string
          entity_type: string
          id: string
          requested_path: string
          updated_at: string
        }
        Insert: {
          account_id: string
          actual_path: string
          created_at?: string
          entity_id: string
          entity_type: string
          id?: string
          requested_path: string
          updated_at?: string
        }
        Update: {
          account_id?: string
          actual_path?: string
          created_at?: string
          entity_id?: string
          entity_type?: string
          id?: string
          requested_path?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_folder_map_account_id_fkey"
            columns: ["account_id"]
            isOneToOne: false
            referencedRelation: "mail_inbound_accounts"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_inbound_accounts: {
        Row: {
          backfill_months: number
          created_at: string
          folder_style: string
          id: string
          imap_host: string
          imap_port: number
          imap_security: string
          imap_username: string
          label: string
          last_checked_at: string | null
          last_error: string | null
          last_sync_at: string | null
          owner_id: string | null
          secret_id: string | null
          status: string
          sync_state: Json
          updated_at: string
          watch_folders: string[]
          workspace_id: string
        }
        Insert: {
          backfill_months?: number
          created_at?: string
          folder_style?: string
          id?: string
          imap_host: string
          imap_port: number
          imap_security?: string
          imap_username: string
          label: string
          last_checked_at?: string | null
          last_error?: string | null
          last_sync_at?: string | null
          owner_id?: string | null
          secret_id?: string | null
          status?: string
          sync_state?: Json
          updated_at?: string
          watch_folders?: string[]
          workspace_id: string
        }
        Update: {
          backfill_months?: number
          created_at?: string
          folder_style?: string
          id?: string
          imap_host?: string
          imap_port?: number
          imap_security?: string
          imap_username?: string
          label?: string
          last_checked_at?: string | null
          last_error?: string | null
          last_sync_at?: string | null
          owner_id?: string | null
          secret_id?: string | null
          status?: string
          sync_state?: Json
          updated_at?: string
          watch_folders?: string[]
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_inbound_accounts_owner_id_fkey"
            columns: ["owner_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_inbound_accounts_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_label_evaluations: {
        Row: {
          attempts: number
          claimed_at: string | null
          evaluated_at: string | null
          last_error: string | null
          leased_until: string | null
          message_id: string
          next_attempt_at: string
          priority: number
          requested_at: string
          state: string
          workspace_id: string
        }
        Insert: {
          attempts?: number
          claimed_at?: string | null
          evaluated_at?: string | null
          last_error?: string | null
          leased_until?: string | null
          message_id: string
          next_attempt_at?: string
          priority?: number
          requested_at?: string
          state?: string
          workspace_id: string
        }
        Update: {
          attempts?: number
          claimed_at?: string | null
          evaluated_at?: string | null
          last_error?: string | null
          leased_until?: string | null
          message_id?: string
          next_attempt_at?: string
          priority?: number
          requested_at?: string
          state?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_label_evaluations_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: true
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_label_evaluations_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_labels: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          created_by: string | null
          description: string
          hidden: boolean
          id: string
          name: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          description: string
          hidden?: boolean
          id?: string
          name: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          description?: string
          hidden?: boolean
          id?: string
          name?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_labels_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_labels_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_message_labels: {
        Row: {
          applied: boolean
          label_id: string
          message_id: string
          set_at: string
          set_by: string | null
          source: string
          workspace_id: string
        }
        Insert: {
          applied?: boolean
          label_id: string
          message_id: string
          set_at?: string
          set_by?: string | null
          source: string
          workspace_id: string
        }
        Update: {
          applied?: boolean
          label_id?: string
          message_id?: string
          set_at?: string
          set_by?: string | null
          source?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_message_labels_label_id_fkey"
            columns: ["label_id"]
            isOneToOne: false
            referencedRelation: "mail_labels"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_labels_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_labels_set_by_fkey"
            columns: ["set_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_labels_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_message_occurrences: {
        Row: {
          account_id: string
          flags: string[]
          folder: string
          message_id: string
          seen_at: string
          uid: number
        }
        Insert: {
          account_id: string
          flags?: string[]
          folder: string
          message_id: string
          seen_at?: string
          uid: number
        }
        Update: {
          account_id?: string
          flags?: string[]
          folder?: string
          message_id?: string
          seen_at?: string
          uid?: number
        }
        Relationships: [
          {
            foreignKeyName: "mail_message_occurrences_account_id_fkey"
            columns: ["account_id"]
            isOneToOne: false
            referencedRelation: "mail_inbound_accounts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_occurrences_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_message_reads: {
        Row: {
          message_id: string
          read_at: string
          user_id: string
        }
        Insert: {
          message_id: string
          read_at?: string
          user_id: string
        }
        Update: {
          message_id?: string
          read_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_message_reads_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_reads_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_message_transfers: {
        Row: {
          created_at: string
          message_id: string
          recipient_id: string
          transferred_by: string | null
          workspace_id: string
        }
        Insert: {
          created_at?: string
          message_id: string
          recipient_id: string
          transferred_by?: string | null
          workspace_id: string
        }
        Update: {
          created_at?: string
          message_id?: string
          recipient_id?: string
          transferred_by?: string | null
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_message_transfers_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_transfers_recipient_id_fkey"
            columns: ["recipient_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_transfers_transferred_by_fkey"
            columns: ["transferred_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_message_transfers_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_messages: {
        Row: {
          bcc_addresses: string[]
          body_html: string | null
          body_skip_reason: string | null
          body_text: string | null
          card_id: string | null
          cc_addresses: string[]
          classification: string
          classified_at: string | null
          classified_by: string | null
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          direction: string
          filed_at: string | null
          from_address: string
          from_name: string | null
          id: string
          raw_size_bytes: number | null
          received_at: string
          references_ids: string[]
          rfc822_message_id: string
          sent_at: string | null
          subject: string | null
          suggested_at: string | null
          suggested_card_id: string | null
          to_addresses: string[]
          workspace_id: string
          concerns_me: boolean | null
          is_read: boolean | null
          mailbox_trash_permitted: boolean | null
        }
        Insert: {
          bcc_addresses?: string[]
          body_html?: string | null
          body_skip_reason?: string | null
          body_text?: string | null
          card_id?: string | null
          cc_addresses?: string[]
          classification?: string
          classified_at?: string | null
          classified_by?: string | null
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          direction?: string
          filed_at?: string | null
          from_address: string
          from_name?: string | null
          id?: string
          raw_size_bytes?: number | null
          received_at?: string
          references_ids?: string[]
          rfc822_message_id: string
          sent_at?: string | null
          subject?: string | null
          suggested_at?: string | null
          suggested_card_id?: string | null
          to_addresses?: string[]
          workspace_id: string
        }
        Update: {
          bcc_addresses?: string[]
          body_html?: string | null
          body_skip_reason?: string | null
          body_text?: string | null
          card_id?: string | null
          cc_addresses?: string[]
          classification?: string
          classified_at?: string | null
          classified_by?: string | null
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          direction?: string
          filed_at?: string | null
          from_address?: string
          from_name?: string | null
          id?: string
          raw_size_bytes?: number | null
          received_at?: string
          references_ids?: string[]
          rfc822_message_id?: string
          sent_at?: string | null
          subject?: string | null
          suggested_at?: string | null
          suggested_card_id?: string | null
          to_addresses?: string[]
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_messages_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_messages_classified_by_fkey"
            columns: ["classified_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_messages_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_messages_suggested_card_id_fkey"
            columns: ["suggested_card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_messages_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_outbound_identities: {
        Row: {
          created_at: string
          daily_quota: number | null
          from_address: string
          from_name: string | null
          id: string
          is_default: boolean
          label: string
          last_checked_at: string | null
          last_error: string | null
          owner_id: string | null
          secret_id: string | null
          signature_text: string | null
          smtp_host: string
          smtp_port: number
          smtp_security: string
          smtp_username: string
          status: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          daily_quota?: number | null
          from_address: string
          from_name?: string | null
          id?: string
          is_default?: boolean
          label: string
          last_checked_at?: string | null
          last_error?: string | null
          owner_id?: string | null
          secret_id?: string | null
          signature_text?: string | null
          smtp_host: string
          smtp_port: number
          smtp_security?: string
          smtp_username: string
          status?: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          daily_quota?: number | null
          from_address?: string
          from_name?: string | null
          id?: string
          is_default?: boolean
          label?: string
          last_checked_at?: string | null
          last_error?: string | null
          owner_id?: string | null
          secret_id?: string | null
          signature_text?: string | null
          smtp_host?: string
          smtp_port?: number
          smtp_security?: string
          smtp_username?: string
          status?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_outbound_identities_owner_id_fkey"
            columns: ["owner_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbound_identities_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_outbox: {
        Row: {
          attachments: Json
          attempts: number
          bcc_addrs: string[]
          body_text: string
          cancelled_at: string | null
          cancelled_by: string | null
          card_id: string | null
          cc_addrs: string[]
          created_at: string
          created_by: string | null
          from_address: string | null
          id: string
          identity_id: string
          in_reply_to_message_id: string | null
          kind: string
          last_error: string | null
          next_attempt_at: string
          reserved_at: string | null
          rfc822_message_id: string | null
          sent_at: string | null
          sent_message_id: string | null
          status: string
          subject: string | null
          to_addrs: string[]
          updated_at: string
          workspace_id: string
        }
        Insert: {
          attachments?: Json
          attempts?: number
          bcc_addrs?: string[]
          body_text: string
          cancelled_at?: string | null
          cancelled_by?: string | null
          card_id?: string | null
          cc_addrs?: string[]
          created_at?: string
          created_by?: string | null
          from_address?: string | null
          id?: string
          identity_id: string
          in_reply_to_message_id?: string | null
          kind?: string
          last_error?: string | null
          next_attempt_at?: string
          reserved_at?: string | null
          rfc822_message_id?: string | null
          sent_at?: string | null
          sent_message_id?: string | null
          status?: string
          subject?: string | null
          to_addrs: string[]
          updated_at?: string
          workspace_id: string
        }
        Update: {
          attachments?: Json
          attempts?: number
          bcc_addrs?: string[]
          body_text?: string
          cancelled_at?: string | null
          cancelled_by?: string | null
          card_id?: string | null
          cc_addrs?: string[]
          created_at?: string
          created_by?: string | null
          from_address?: string | null
          id?: string
          identity_id?: string
          in_reply_to_message_id?: string | null
          kind?: string
          last_error?: string | null
          next_attempt_at?: string
          reserved_at?: string | null
          rfc822_message_id?: string | null
          sent_at?: string | null
          sent_message_id?: string | null
          status?: string
          subject?: string | null
          to_addrs?: string[]
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_outbox_cancelled_by_fkey"
            columns: ["cancelled_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_card_id_fkey"
            columns: ["card_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_identity_id_fkey"
            columns: ["identity_id"]
            isOneToOne: false
            referencedRelation: "mail_outbound_identities"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_in_reply_to_message_id_fkey"
            columns: ["in_reply_to_message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_sent_message_id_fkey"
            columns: ["sent_message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_outbox_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_sequence_steps: {
        Row: {
          created_at: string
          delai_jours: number
          id: string
          position: number
          sequence_id: string
          template_id: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          delai_jours: number
          id?: string
          position: number
          sequence_id: string
          template_id: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          delai_jours?: number
          id?: string
          position?: number
          sequence_id?: string
          template_id?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_sequence_steps_sequence_id_fkey"
            columns: ["sequence_id"]
            isOneToOne: false
            referencedRelation: "mail_sequences"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_sequence_steps_sequence_workspace_fkey"
            columns: ["sequence_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "mail_sequences"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "mail_sequence_steps_template_id_fkey"
            columns: ["template_id"]
            isOneToOne: false
            referencedRelation: "mail_templates"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_sequence_steps_template_workspace_fkey"
            columns: ["template_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "mail_templates"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "mail_sequence_steps_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_sequences: {
        Row: {
          created_at: string
          created_by: string | null
          id: string
          name: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          id?: string
          name: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          id?: string
          name?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_sequences_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_sequences_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_templates: {
        Row: {
          body_text: string
          created_at: string
          created_by: string | null
          id: string
          name: string
          subject: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          body_text: string
          created_at?: string
          created_by?: string | null
          id?: string
          name: string
          subject: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          body_text?: string
          created_at?: string
          created_by?: string | null
          id?: string
          name?: string
          subject?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_templates_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_templates_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_thread_snoozes: {
        Row: {
          created_at: string
          snoozed_by: string | null
          snoozed_until: string
          thread_key: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          snoozed_by?: string | null
          snoozed_until: string
          thread_key: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          snoozed_by?: string | null
          snoozed_until?: string
          thread_key?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_thread_snoozes_snoozed_by_fkey"
            columns: ["snoozed_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_thread_snoozes_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mail_trash_moves: {
        Row: {
          account_id: string
          attempts: number
          created_at: string
          done_at: string | null
          folder: string
          id: string
          last_error: string | null
          message_id: string
          next_attempt_at: string
          requested_by: string | null
          state: string
          uid: number
          workspace_id: string
        }
        Insert: {
          account_id: string
          attempts?: number
          created_at?: string
          done_at?: string | null
          folder: string
          id?: string
          last_error?: string | null
          message_id: string
          next_attempt_at?: string
          requested_by?: string | null
          state?: string
          uid: number
          workspace_id: string
        }
        Update: {
          account_id?: string
          attempts?: number
          created_at?: string
          done_at?: string | null
          folder?: string
          id?: string
          last_error?: string | null
          message_id?: string
          next_attempt_at?: string
          requested_by?: string | null
          state?: string
          uid?: number
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mail_trash_moves_account_id_fkey"
            columns: ["account_id"]
            isOneToOne: false
            referencedRelation: "mail_inbound_accounts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_trash_moves_message_id_fkey"
            columns: ["message_id"]
            isOneToOne: false
            referencedRelation: "mail_messages"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_trash_moves_requested_by_fkey"
            columns: ["requested_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mail_trash_moves_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mcp_accounts: {
        Row: {
          email: string
          first_connected_at: string
          last_active_at: string
          name: string
          sub: string
        }
        Insert: {
          email: string
          first_connected_at?: string
          last_active_at?: string
          name: string
          sub: string
        }
        Update: {
          email?: string
          first_connected_at?: string
          last_active_at?: string
          name?: string
          sub?: string
        }
        Relationships: []
      }
      mcp_calls: {
        Row: {
          created_at: string
          duration_ms: number
          id: number
          outcome: string
          sub: string
          tool: string
          workspace_id: string | null
        }
        Insert: {
          created_at?: string
          duration_ms: number
          id?: never
          outcome: string
          sub: string
          tool: string
          workspace_id?: string | null
        }
        Update: {
          created_at?: string
          duration_ms?: number
          id?: never
          outcome?: string
          sub?: string
          tool?: string
          workspace_id?: string | null
        }
        Relationships: []
      }
      mcp_grants: {
        Row: {
          action: string
          family: string
          granted_at: string
          granted_by: string | null
          sub: string
          workspace_id: string
        }
        Insert: {
          action: string
          family: string
          granted_at?: string
          granted_by?: string | null
          sub: string
          workspace_id: string
        }
        Update: {
          action?: string
          family?: string
          granted_at?: string
          granted_by?: string | null
          sub?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mcp_grants_granted_by_fkey"
            columns: ["granted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mcp_grants_sub_fkey"
            columns: ["sub"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mcp_grants_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      mcp_prompts: {
        Row: {
          body: string
          created_at: string
          created_by: string | null
          description: string
          id: string
          key: string
          title: string
          updated_at: string
          updated_by: string | null
          workspace_id: string
        }
        Insert: {
          body: string
          created_at?: string
          created_by?: string | null
          description: string
          id?: string
          key: string
          title: string
          updated_at?: string
          updated_by?: string | null
          workspace_id: string
        }
        Update: {
          body?: string
          created_at?: string
          created_by?: string | null
          description?: string
          id?: string
          key?: string
          title?: string
          updated_at?: string
          updated_by?: string | null
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "mcp_prompts_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mcp_prompts_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mcp_prompts_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      notification_preferences: {
        Row: {
          in_app: boolean
          profile_id: string
          type: string
          updated_at: string
        }
        Insert: {
          in_app?: boolean
          profile_id: string
          type: string
          updated_at?: string
        }
        Update: {
          in_app?: boolean
          profile_id?: string
          type?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "notification_preferences_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      notifications: {
        Row: {
          created_at: string
          id: string
          payload: Json
          read_at: string | null
          recipient_id: string
          subject_card_id: string | null
          subject_organization_id: string | null
          type: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          payload?: Json
          read_at?: string | null
          recipient_id: string
          subject_card_id?: string | null
          subject_organization_id?: string | null
          type: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          id?: string
          payload?: Json
          read_at?: string | null
          recipient_id?: string
          subject_card_id?: string | null
          subject_organization_id?: string | null
          type?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "notifications_recipient_id_fkey"
            columns: ["recipient_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "notifications_subject_card_id_workspace_id_fkey"
            columns: ["subject_card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "notifications_subject_organization_fkey"
            columns: ["subject_organization_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organizations"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "notifications_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      organization_categories: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          created_by: string | null
          id: string
          name: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          id?: string
          name: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          created_by?: string | null
          id?: string
          name?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "organization_categories_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "organization_categories_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      organization_category_links: {
        Row: {
          category_id: string
          created_at: string
          created_by: string | null
          organization_id: string
          workspace_id: string
        }
        Insert: {
          category_id: string
          created_at?: string
          created_by?: string | null
          organization_id: string
          workspace_id: string
        }
        Update: {
          category_id?: string
          created_at?: string
          created_by?: string | null
          organization_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "organization_category_links_category_fkey"
            columns: ["category_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organization_categories"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "organization_category_links_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "organization_category_links_organization_fkey"
            columns: ["organization_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organizations"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      organization_comment_mentions: {
        Row: {
          comment_id: string
          created_at: string
          profile_id: string
          workspace_id: string
        }
        Insert: {
          comment_id: string
          created_at?: string
          profile_id: string
          workspace_id: string
        }
        Update: {
          comment_id?: string
          created_at?: string
          profile_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "organization_comment_mentions_comment_fkey"
            columns: ["comment_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organization_comments"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "organization_comment_mentions_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "organization_comment_mentions_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      organization_comments: {
        Row: {
          author_id: string | null
          body: string
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          edited_at: string | null
          id: string
          organization_id: string
          workspace_id: string
        }
        Insert: {
          author_id?: string | null
          body: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          edited_at?: string | null
          id?: string
          organization_id: string
          workspace_id: string
        }
        Update: {
          author_id?: string | null
          body?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          edited_at?: string | null
          id?: string
          organization_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "organization_comments_author_id_fkey"
            columns: ["author_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "organization_comments_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "organization_comments_organization_fkey"
            columns: ["organization_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "organizations"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      organizations: {
        Row: {
          created_at: string
          domain: string | null
          id: string
          name: string
          updated_at: string
          website: string | null
          workspace_id: string
        }
        Insert: {
          created_at?: string
          domain?: string | null
          id?: string
          name: string
          updated_at?: string
          website?: string | null
          workspace_id: string
        }
        Update: {
          created_at?: string
          domain?: string | null
          id?: string
          name?: string
          updated_at?: string
          website?: string | null
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "organizations_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      platform_events: {
        Row: {
          action: string
          actor_id: string | null
          created_at: string
          details: Json
          id: number
          workspace_id: string | null
        }
        Insert: {
          action: string
          actor_id?: string | null
          created_at?: string
          details?: Json
          id?: never
          workspace_id?: string | null
        }
        Update: {
          action?: string
          actor_id?: string | null
          created_at?: string
          details?: Json
          id?: never
          workspace_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "platform_events_actor_id_fkey"
            columns: ["actor_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      profiles: {
        Row: {
          avatar_url: string | null
          created_at: string
          email: string | null
          full_name: string
          id: string
          locale: string
          updated_at: string
        }
        Insert: {
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name: string
          id: string
          locale?: string
          updated_at?: string
        }
        Update: {
          avatar_url?: string | null
          created_at?: string
          email?: string | null
          full_name?: string
          id?: string
          locale?: string
          updated_at?: string
        }
        Relationships: []
      }
      saved_views: {
        Row: {
          channel_id: string
          created_at: string
          filters: Json
          id: string
          name: string
          owner_id: string
          updated_at: string
          visibility: string
          workspace_id: string
        }
        Insert: {
          channel_id: string
          created_at?: string
          filters?: Json
          id?: string
          name: string
          owner_id?: string
          updated_at?: string
          visibility?: string
          workspace_id: string
        }
        Update: {
          channel_id?: string
          created_at?: string
          filters?: Json
          id?: string
          name?: string
          owner_id?: string
          updated_at?: string
          visibility?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "saved_views_channel_fkey"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "saved_views_owner_id_fkey"
            columns: ["owner_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      sso_sessions: {
        Row: {
          created_at: string
          expires_at: string
          handle_fingerprint: string
          id: string
          refresh_token: string
          renewed_at: string
          sub: string
        }
        Insert: {
          created_at?: string
          expires_at: string
          handle_fingerprint: string
          id?: string
          refresh_token: string
          renewed_at?: string
          sub: string
        }
        Update: {
          created_at?: string
          expires_at?: string
          handle_fingerprint?: string
          id?: string
          refresh_token?: string
          renewed_at?: string
          sub?: string
        }
        Relationships: [
          {
            foreignKeyName: "sso_sessions_sub_fkey"
            columns: ["sub"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      staff_costs: {
        Row: {
          created_at: string
          created_by: string | null
          currency: string
          day_quarter_cost: number
          effective_on: string
          id: string
          profile_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          created_by?: string | null
          currency?: string
          day_quarter_cost: number
          effective_on: string
          id?: string
          profile_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          currency?: string
          day_quarter_cost?: number
          effective_on?: string
          id?: string
          profile_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "staff_costs_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "staff_costs_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "staff_costs_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      superadmins: {
        Row: {
          granted_at: string
          granted_by: string | null
          sub: string
        }
        Insert: {
          granted_at?: string
          granted_by?: string | null
          sub: string
        }
        Update: {
          granted_at?: string
          granted_by?: string | null
          sub?: string
        }
        Relationships: [
          {
            foreignKeyName: "superadmins_granted_by_fkey"
            columns: ["granted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "superadmins_sub_fkey"
            columns: ["sub"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      time_entries: {
        Row: {
          card_id: string | null
          channel_id: string | null
          created_at: string
          created_by: string | null
          id: string
          minutes: number
          profile_id: string
          track_id: string | null
          updated_at: string
          updated_by: string | null
          worked_on: string
          workspace_id: string
        }
        Insert: {
          card_id?: string | null
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          minutes: number
          profile_id: string
          track_id?: string | null
          updated_at?: string
          updated_by?: string | null
          worked_on: string
          workspace_id: string
        }
        Update: {
          card_id?: string | null
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          minutes?: number
          profile_id?: string
          track_id?: string | null
          updated_at?: string
          updated_by?: string | null
          worked_on?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "time_entries_card_fkey"
            columns: ["card_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "cards"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "time_entries_channel_fkey"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "time_entries_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "time_entries_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "time_entries_track_fkey"
            columns: ["track_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "time_entries_updated_by_fkey"
            columns: ["updated_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "time_entries_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      track_members: {
        Row: {
          access: string
          created_at: string
          track_id: string
          user_id: string
        }
        Insert: {
          access: string
          created_at?: string
          track_id: string
          user_id: string
        }
        Update: {
          access?: string
          created_at?: string
          track_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "track_members_track_id_fkey"
            columns: ["track_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "track_members_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      track_moves: {
        Row: {
          from_workspace_id: string
          id: number
          moved_at: string
          moved_by: string | null
          to_workspace_id: string
          track_id: string
          track_slug: string
        }
        Insert: {
          from_workspace_id: string
          id?: never
          moved_at?: string
          moved_by?: string | null
          to_workspace_id: string
          track_id: string
          track_slug: string
        }
        Update: {
          from_workspace_id?: string
          id?: never
          moved_at?: string
          moved_by?: string | null
          to_workspace_id?: string
          track_id?: string
          track_slug?: string
        }
        Relationships: [
          {
            foreignKeyName: "track_moves_from_workspace_id_fkey"
            columns: ["from_workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "track_moves_moved_by_fkey"
            columns: ["moved_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "track_moves_to_workspace_id_fkey"
            columns: ["to_workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "track_moves_track_id_fkey"
            columns: ["track_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id"]
          },
        ]
      }
      tracks: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          description: string | null
          icon: string
          id: string
          name: string
          position: number
          slug: string
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          icon?: string
          id?: string
          name: string
          position: number
          slug: string
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          deleted_at?: string | null
          deleted_by?: string | null
          description?: string | null
          icon?: string
          id?: string
          name?: string
          position?: number
          slug?: string
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "tracks_deleted_by_fkey"
            columns: ["deleted_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "tracks_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      webhook_deliveries: {
        Row: {
          attempts: number
          created_at: string
          endpoint_id: string
          event: string
          event_id: string
          id: string
          last_attempt_at: string | null
          last_error: string | null
          last_status_code: number | null
          next_attempt_at: string | null
          payload: Json
          redelivery_of: string | null
          status: string
          workspace_id: string
        }
        Insert: {
          attempts?: number
          created_at?: string
          endpoint_id: string
          event: string
          event_id: string
          id?: string
          last_attempt_at?: string | null
          last_error?: string | null
          last_status_code?: number | null
          next_attempt_at?: string | null
          payload: Json
          redelivery_of?: string | null
          status?: string
          workspace_id: string
        }
        Update: {
          attempts?: number
          created_at?: string
          endpoint_id?: string
          event?: string
          event_id?: string
          id?: string
          last_attempt_at?: string | null
          last_error?: string | null
          last_status_code?: number | null
          next_attempt_at?: string | null
          payload?: Json
          redelivery_of?: string | null
          status?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "webhook_deliveries_endpoint_fk"
            columns: ["endpoint_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "webhook_endpoints"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "webhook_deliveries_redelivery_of_fkey"
            columns: ["redelivery_of"]
            isOneToOne: false
            referencedRelation: "webhook_deliveries"
            referencedColumns: ["id"]
          },
        ]
      }
      webhook_endpoints: {
        Row: {
          channel_id: string | null
          created_at: string
          created_by: string | null
          enabled: boolean
          events: string[]
          id: string
          name: string
          secret_id: string
          updated_at: string
          url: string
          workspace_id: string
        }
        Insert: {
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          enabled?: boolean
          events: string[]
          id?: string
          name: string
          secret_id: string
          updated_at?: string
          url: string
          workspace_id: string
        }
        Update: {
          channel_id?: string | null
          created_at?: string
          created_by?: string | null
          enabled?: boolean
          events?: string[]
          id?: string
          name?: string
          secret_id?: string
          updated_at?: string
          url?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "webhook_endpoints_channel_fk"
            columns: ["channel_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "channels"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "webhook_endpoints_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "webhook_endpoints_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workflow_nodes_catalog: {
        Row: {
          archived_at: string | null
          color: string
          created_at: string
          default_probability: number | null
          default_stale_after_days: number | null
          description: string | null
          id: string
          key: string
          kind: string
          label: string
          position: number
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          color?: string
          created_at?: string
          default_probability?: number | null
          default_stale_after_days?: number | null
          description?: string | null
          id?: string
          key: string
          kind?: string
          label: string
          position: number
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          color?: string
          created_at?: string
          default_probability?: number | null
          default_stale_after_days?: number | null
          description?: string | null
          id?: string
          key?: string
          kind?: string
          label?: string
          position?: number
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_nodes_catalog_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workflow_step_checklist_items: {
        Row: {
          archived_at: string | null
          created_at: string
          created_by: string | null
          id: string
          label: string
          position: number
          step_id: string
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          label: string
          position?: number
          step_id: string
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          created_at?: string
          created_by?: string | null
          id?: string
          label?: string
          position?: number
          step_id?: string
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_step_checklist_items_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workflow_step_checklist_items_step_fkey"
            columns: ["step_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_steps"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "workflow_step_checklist_items_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workflow_steps: {
        Row: {
          created_at: string
          description_override: string | null
          id: string
          is_initial: boolean
          label_override: string | null
          node_id: string
          position: number
          probability_override: number | null
          stale_after_days: number | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          description_override?: string | null
          id?: string
          is_initial?: boolean
          label_override?: string | null
          node_id: string
          position: number
          probability_override?: number | null
          stale_after_days?: number | null
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          description_override?: string | null
          id?: string
          is_initial?: boolean
          label_override?: string | null
          node_id?: string
          position?: number
          probability_override?: number | null
          stale_after_days?: number | null
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_steps_node_id_workspace_id_fkey"
            columns: ["node_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_nodes_catalog"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_steps_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_steps_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_steps_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      workflow_transition_required_checklist_items: {
        Row: {
          created_at: string
          step_item_id: string
          transition_id: string
        }
        Insert: {
          created_at?: string
          step_item_id: string
          transition_id: string
        }
        Update: {
          created_at?: string
          step_item_id?: string
          transition_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_transition_required_checklist_items_step_item_id_fkey"
            columns: ["step_item_id"]
            isOneToOne: false
            referencedRelation: "workflow_step_checklist_items"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workflow_transition_required_checklist_items_transition_id_fkey"
            columns: ["transition_id"]
            isOneToOne: false
            referencedRelation: "workflow_transitions"
            referencedColumns: ["id"]
          },
        ]
      }
      workflow_transition_required_common_fields: {
        Row: {
          common_field_id: string
          created_at: string
          transition_id: string
          workspace_id: string
        }
        Insert: {
          common_field_id: string
          created_at?: string
          transition_id: string
          workspace_id: string
        }
        Update: {
          common_field_id?: string
          created_at?: string
          transition_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_transition_required_common_fields_field_fkey"
            columns: ["common_field_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "card_common_fields"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_transition_required_common_fields_transition_fkey"
            columns: ["transition_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_transitions"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      workflow_transition_required_fields: {
        Row: {
          field_id: string
          transition_id: string
        }
        Insert: {
          field_id: string
          transition_id: string
        }
        Update: {
          field_id?: string
          transition_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_transition_required_fields_field_id_fkey"
            columns: ["field_id"]
            isOneToOne: false
            referencedRelation: "form_fields"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workflow_transition_required_fields_transition_id_fkey"
            columns: ["transition_id"]
            isOneToOne: false
            referencedRelation: "workflow_transitions"
            referencedColumns: ["id"]
          },
        ]
      }
      workflow_transitions: {
        Row: {
          created_at: string
          from_step_id: string
          id: string
          label: string | null
          require_comment: boolean
          to_step_id: string
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          from_step_id: string
          id?: string
          label?: string | null
          require_comment?: boolean
          to_step_id: string
          updated_at?: string
          workflow_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          from_step_id?: string
          id?: string
          label?: string | null
          require_comment?: boolean
          to_step_id?: string
          updated_at?: string
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_transitions_from_step_fkey"
            columns: ["from_step_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_steps"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "workflow_transitions_to_step_fkey"
            columns: ["to_step_id", "workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_steps"
            referencedColumns: ["id", "workflow_id"]
          },
          {
            foreignKeyName: "workflow_transitions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_transitions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_transitions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
        ]
      }
      workflow_versions: {
        Row: {
          composition: Json
          composition_fingerprint: string
          id: string
          note: string | null
          published_at: string
          published_by: string | null
          version_number: number
          workflow_id: string
          workspace_id: string
        }
        Insert: {
          composition: Json
          composition_fingerprint: string
          id?: string
          note?: string | null
          published_at?: string
          published_by?: string | null
          version_number: number
          workflow_id: string
          workspace_id: string
        }
        Update: {
          composition?: Json
          composition_fingerprint?: string
          id?: string
          note?: string | null
          published_at?: string
          published_by?: string | null
          version_number?: number
          workflow_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflow_versions_published_by_fkey"
            columns: ["published_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workflow_versions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_versions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_versions_workflow_id_workspace_id_fkey"
            columns: ["workflow_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "workflow_versions_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workflows: {
        Row: {
          archived_at: string | null
          created_at: string
          derived_at: string | null
          derived_from_workflow_id: string | null
          id: string
          is_default: boolean
          name: string
          scope: string
          source_composition_fingerprint: string | null
          track_id: string | null
          updated_at: string
          workspace_id: string
        }
        Insert: {
          archived_at?: string | null
          created_at?: string
          derived_at?: string | null
          derived_from_workflow_id?: string | null
          id?: string
          is_default?: boolean
          name: string
          scope?: string
          source_composition_fingerprint?: string | null
          track_id?: string | null
          updated_at?: string
          workspace_id: string
        }
        Update: {
          archived_at?: string | null
          created_at?: string
          derived_at?: string | null
          derived_from_workflow_id?: string | null
          id?: string
          is_default?: boolean
          name?: string
          scope?: string
          source_composition_fingerprint?: string | null
          track_id?: string | null
          updated_at?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workflows_derived_from_workflow_id_fkey"
            columns: ["derived_from_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["source_workflow_id"]
          },
          {
            foreignKeyName: "workflows_derived_from_workflow_id_fkey"
            columns: ["derived_from_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflow_derivations"
            referencedColumns: ["workflow_id"]
          },
          {
            foreignKeyName: "workflows_derived_from_workflow_id_fkey"
            columns: ["derived_from_workflow_id"]
            isOneToOne: false
            referencedRelation: "workflows"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workflows_track_id_workspace_id_fkey"
            columns: ["track_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "workflows_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workspace_invitations: {
        Row: {
          created_at: string
          email: string
          invited_by: string | null
          role: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          email: string
          invited_by?: string | null
          role: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          email?: string
          invited_by?: string | null
          role?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workspace_invitations_invited_by_fkey"
            columns: ["invited_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workspace_invitations_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workspace_members: {
        Row: {
          created_at: string
          role: string
          user_id: string
          workspace_id: string
        }
        Insert: {
          created_at?: string
          role: string
          user_id: string
          workspace_id: string
        }
        Update: {
          created_at?: string
          role?: string
          user_id?: string
          workspace_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "workspace_members_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "workspace_members_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
      workspaces: {
        Row: {
          card_address_prefix: string
          created_at: string
          id: string
          inbound_domain: string | null
          name: string
          settings: Json
          slug: string
          timezone: string
          updated_at: string
        }
        Insert: {
          card_address_prefix?: string
          created_at?: string
          id?: string
          inbound_domain?: string | null
          name: string
          settings?: Json
          slug: string
          timezone?: string
          updated_at?: string
        }
        Update: {
          card_address_prefix?: string
          created_at?: string
          id?: string
          inbound_domain?: string | null
          name?: string
          settings?: Json
          slug?: string
          timezone?: string
          updated_at?: string
        }
        Relationships: []
      }
    }
    Views: {
      workflow_derivations: {
        Row: {
          current_source_composition_fingerprint: string | null
          derived_at: string | null
          name: string | null
          source_archived_at: string | null
          source_composition_fingerprint: string | null
          source_modified_at: string | null
          source_modified_since_copy: boolean | null
          source_name: string | null
          source_workflow_id: string | null
          track_id: string | null
          workflow_id: string | null
          workspace_id: string | null
        }
        Relationships: [
          {
            foreignKeyName: "workflows_track_id_workspace_id_fkey"
            columns: ["track_id", "workspace_id"]
            isOneToOne: false
            referencedRelation: "tracks"
            referencedColumns: ["id", "workspace_id"]
          },
          {
            foreignKeyName: "workflows_workspace_id_fkey"
            columns: ["workspace_id"]
            isOneToOne: false
            referencedRelation: "workspaces"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Functions: {
      accept_ai_suggestion: { Args: { p_suggestion: string }; Returns: string }
      acces_effectif_membre: {
        Args: { p_user: string; p_ws: string }
        Returns: {
          acces_effectif: string
          acces_pose: string
          archive: boolean
          id: string
          lisible_par_un_channel: boolean
          nom: string
          objet: string
          track_id: string
        }[]
      }
      acknowledge_unscanned_attachment: {
        Args: { p_attachment_id: string }
        Returns: string
      }
      administration_permise: {
        Args: { w: Database["public"]["Tables"]["workspaces"]["Row"] }
        Returns: boolean
      }
      anonymize_contact: {
        Args: { p_confirmation: string; p_contact: string }
        Returns: undefined
      }
      armer_sequence_relance: {
        Args: {
          p_identity_id: string
          p_placement: string
          p_sequence_id: string
        }
        Returns: string
      }
      attach_card: {
        Args: { p_card: string; p_channel: string }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      authorize_mail_connection_test: {
        Args: { p_id: string; p_target: string }
        Returns: undefined
      }
      block_sender: {
        Args: { p_address: string; p_workspace_id: string }
        Returns: Json
      }
      blocked_sender_impact: {
        Args: { p_address: string; p_workspace_id: string }
        Returns: number
      }
      board_lane_assignment: {
        Args: { p_channel: string }
        Returns: {
          lane_id: string
          placement_id: string
        }[]
      }
      board_lanes: {
        Args: { p_channel: string }
        Returns: {
          channel_count: number
          collapsed: boolean
          is_imported: boolean
          kind: string
          lane_id: string
          member_count: number
          name: string
          position: number
          scope: string
        }[]
      }
      cancel_outbound_email: { Args: { p_outbox_id: string }; Returns: string }
      cards_figees: {
        Args: never
        Returns: {
          card_id: string
          channel_id: string
          entered_step_at: string
          jours_dans_etape: number
          owner_id: string
          retard_jours: number
          seuil_jours: number
          step_id: string
          title: string
          workspace_id: string
        }[]
      }
      change_channel_workflow: {
        Args: {
          channel_id: string
          discard_field_values?: boolean
          step_mapping: Json
          workflow_id: string
        }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }[]
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: false
          isSetofReturn: true
        }
      }
      chemin_dossier_card: { Args: { p_card_id: string }; Returns: string }
      chemin_dossier_entite: {
        Args: { p_id: string; p_type: string }
        Returns: string
      }
      claim_attachment_texts: {
        Args: { p_limit?: number }
        Returns: {
          attachment_id: string
          attempt: number
          filename: string
          mime_type: string
          storage_path: string
        }[]
      }
      claim_label_evaluations: {
        Args: { p_limit?: number }
        Returns: {
          body_html: string
          body_text: string
          from_address: string
          from_name: string
          labels: Json
          message_id: string
          subject: string
          workspace_id: string
        }[]
      }
      claim_webhook_deliveries: {
        Args: { p_limit?: number }
        Returns: {
          attempt: number
          delivery_id: string
          event: string
          payload: Json
          secret: string
          url: string
        }[]
      }
      classer_message_automatiquement: {
        Args: {
          p_in_reply_to?: string
          p_message_id: string
          p_references?: string[]
        }
        Returns: string
      }
      classification_candidates: {
        Args: {
          p_known_sender?: boolean
          p_limit?: number
          p_message_id: string
          p_search?: string
        }
        Returns: {
          card_id: string
          known_sender: boolean
          path: string
          title: string
        }[]
      }
      classify_message: {
        Args: { p_card_id: string; p_message_id: string }
        Returns: string
      }
      close_server_session: {
        Args: { p_fingerprint: string }
        Returns: undefined
      }
      compare_workflow_versions: {
        Args: { base_version_id: string; target_version_id: string }
        Returns: Json
      }
      compare_workflow_with_source: {
        Args: { workflow_id: string }
        Returns: Json
      }
      concerns_me: {
        Args: { "": Database["public"]["Tables"]["mail_messages"]["Row"] }
        Returns: {
          error: true
        } & "the function public.concerns_me with parameter or with a single unnamed json/jsonb parameter, but no matches were found in the schema cache"
      }
      connector_instructions_publish_base: {
        Args: { p_base: string }
        Returns: undefined
      }
      connector_instructions_text: { Args: never; Returns: string }
      copy_workflow_to_track: {
        Args: { new_name?: string; track_id: string; workflow_id: string }
        Returns: string
      }
      create_invitation: {
        Args: { p_email: string; p_role: string; p_ws: string }
        Returns: string
      }
      create_webhook_endpoint: {
        Args: {
          p_channel?: string
          p_enabled?: boolean
          p_events: string[]
          p_name: string
          p_url: string
          p_workspace: string
        }
        Returns: {
          id: string
          secret: string
        }[]
      }
      creer_affaire: {
        Args: { p_channel: string; p_template?: string; p_titre: string }
        Returns: string
      }
      creer_workflow_de_depart: {
        Args: { p_workspace: string }
        Returns: string
      }
      definir_preference_notification: {
        Args: { p_in_app: boolean; p_type: string }
        Returns: {
          in_app: boolean
          profile_id: string
          type: string
          updated_at: string
        }
        SetofOptions: {
          from: "*"
          to: "notification_preferences"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      delete_message: {
        Args: { p_also_mailbox?: boolean; p_message_id: string }
        Returns: Json
      }
      depots_envoi_abandonnes: {
        Args: { p_age?: string }
        Returns: {
          name: string
        }[]
      }
      detach_card: {
        Args: { discard_field_values?: boolean; p_placement: string }
        Returns: undefined
      }
      discard_email_draft: { Args: { p_draft_id: string }; Returns: undefined }
      dossiers_a_renommer: {
        Args: { p_account_id: string }
        Returns: {
          actual_path: string
          entity_id: string
          entity_type: string
          nouveau_chemin: string
          profondeur: number
          requested_path: string
        }[]
      }
      ecriture_permise:
        | {
            Args: { c: Database["public"]["Tables"]["cards"]["Row"] }
            Returns: boolean
          }
        | {
            Args: { ch: Database["public"]["Tables"]["channels"]["Row"] }
            Returns: boolean
          }
        | {
            Args: { p: Database["public"]["Tables"]["card_placements"]["Row"] }
            Returns: boolean
          }
        | {
            Args: {
              tableau: Database["public"]["Tables"]["goal_boards"]["Row"]
            }
            Returns: boolean
          }
      edition_permise: {
        Args: { w: Database["public"]["Tables"]["workspaces"]["Row"] }
        Returns: boolean
      }
      entonnoir_conversion: {
        Args: never
        Returns: {
          affaires: number
          affaires_sans_montant: number
          affaires_sans_probabilite: number
          channel_id: string
          currency: string
          montant: number
          montant_pondere: number
          node_id: string
          node_key: string
          node_kind: string
          node_label: string
          node_position: number
          track_id: string
          workspace_id: string
        }[]
      }
      etat_messagerie: {
        Args: never
        Returns: {
          account_id: string
          en_attente: number
          en_echec: number
          label: string
          last_error: string
          last_sync_at: string
          status: string
        }[]
      }
      export_cards: {
        Args: { p_channel: string; p_filters?: Json }
        Returns: {
          amount: number
          card_id: string
          channel_slug: string
          currency: string
          labels: string
          next_action: string
          next_action_at: string
          owner_name: string
          step_label: string
          title: string
          track_slug: string
        }[]
      }
      export_contact: { Args: { p_contact: string }; Returns: Json }
      export_contacts: {
        Args: { p_workspace: string }
        Returns: {
          anonymized_at: string
          contact_id: string
          created_at: string
          email: string
          full_name: string
          organization_domain: string
          organization_name: string
          phone: string
          role_title: string
        }[]
      }
      health_commercial: {
        Args: { "": Database["public"]["Tables"]["card_placements"]["Row"] }
        Returns: {
          error: true
        } & "the function public.health_commercial with parameter or with a single unnamed json/jsonb parameter, but no matches were found in the schema cache"
      }
      health_momentum: {
        Args: { "": Database["public"]["Tables"]["card_placements"]["Row"] }
        Returns: {
          error: true
        } & "the function public.health_momentum with parameter or with a single unnamed json/jsonb parameter, but no matches were found in the schema cache"
      }
      import_cards: {
        Args: { p_channel: string; p_dry_run?: boolean; p_rows: Json }
        Returns: {
          card_id: string
          code: string
          line: number
          outcome: string
        }[]
      }
      import_contacts: {
        Args: {
          p_dry_run?: boolean
          p_rows: Json
          p_source?: string
          p_workspace: string
        }
        Returns: {
          code: string
          contact_id: string
          line: number
          organization_created: boolean
          organization_id: string
          outcome: string
        }[]
      }
      inbox_arborescence: {
        Args: { p_only_me?: boolean; p_workspace_id: string }
        Returns: {
          card_id: string
          card_title: string
          channel_id: string
          channel_name: string
          nombre: number
          track_id: string
          track_name: string
          unread_count: number
        }[]
      }
      inbox_assistant_context: {
        Args: { p_workspace_id: string }
        Returns: Json
      }
      inbox_assistant_messages: {
        Args: { p_scope: Json }
        Returns: {
          body_html: string
          body_text: string
          from_address: string
          from_name: string
          message_id: string
          received_at: string
          subject: string
          thread_key: string
          workspace_id: string
        }[]
      }
      inbox_assistant_threads: {
        Args: { p_scope: Json }
        Returns: {
          thread_key: string
          workspace_id: string
        }[]
      }
      inbox_bulk_apply: {
        Args: { p_action: string; p_argument?: Json; p_scope: Json }
        Returns: Json
      }
      inbox_bulk_count: {
        Args: { p_scope: Json }
        Returns: {
          message_count: number
          thread_count: number
        }[]
      }
      inbox_bulk_unknown_senders: {
        Args: { p_scope: Json }
        Returns: {
          address: string
          message_count: number
          suggested_name: string
          suggested_organization_id: string
          suggested_organization_name: string
          workspace_id: string
        }[]
      }
      inbox_hidden_counts: {
        Args: {
          p_card_id?: string
          p_label_ids?: string[]
          p_only_me?: boolean
          p_sender?: string
          p_snoozed_shown?: boolean
          p_workspace_id: string
        }
        Returns: {
          label_id: string
          thread_count: number
        }[]
      }
      inbox_messages: {
        Args: {
          p_card_id?: string
          p_label_ids?: string[]
          p_limit?: number
          p_only_me?: boolean
          p_sender?: string
          p_workspace_id: string
        }
        Returns: {
          bcc_addresses: string[]
          body_html: string | null
          body_skip_reason: string | null
          body_text: string | null
          card_id: string | null
          cc_addresses: string[]
          classification: string
          classified_at: string | null
          classified_by: string | null
          created_at: string
          deleted_at: string | null
          deleted_by: string | null
          direction: string
          filed_at: string | null
          from_address: string
          from_name: string | null
          id: string
          raw_size_bytes: number | null
          received_at: string
          references_ids: string[]
          rfc822_message_id: string
          sent_at: string | null
          subject: string | null
          suggested_at: string | null
          suggested_card_id: string | null
          to_addresses: string[]
          workspace_id: string
        }[]
        SetofOptions: {
          from: "*"
          to: "mail_messages"
          isOneToOne: false
          isSetofReturn: true
        }
      }
      inbox_unread_by_workspace: {
        Args: { p_only_me?: boolean }
        Returns: {
          unread_count: number
          workspace_id: string
        }[]
      }
      interrompre_sequence_relance: {
        Args: { p_enrollment_id: string }
        Returns: undefined
      }
      is_read: {
        Args: { "": Database["public"]["Tables"]["mail_messages"]["Row"] }
        Returns: {
          error: true
        } & "the function public.is_read with parameter or with a single unnamed json/jsonb parameter, but no matches were found in the schema cache"
      }
      is_superadmin: { Args: never; Returns: boolean }
      lane_create: {
        Args: {
          p_kind: string
          p_name: string
          p_placements?: string[]
          p_rule?: Json
          p_scope: string
          p_target: string
        }
        Returns: string
      }
      lane_delete: { Args: { p_lane: string }; Returns: undefined }
      lane_import: {
        Args: { p_channel: string; p_lane: string }
        Returns: undefined
      }
      lane_import_candidates: {
        Args: { p_channel: string }
        Returns: {
          channel_count: number
          kind: string
          lane_id: string
          name: string
          scope: string
        }[]
      }
      lane_place: {
        Args: { p_lane: string; p_placements: string[] }
        Returns: number
      }
      lane_reorder: {
        Args: { p_after?: string; p_channel: string; p_lane: string }
        Returns: undefined
      }
      lane_rule_preview: {
        Args: { p_channel: string; p_rule: Json }
        Returns: number
      }
      lane_set_collapsed: {
        Args: { p_channel: string; p_collapsed: boolean; p_lane: string }
        Returns: undefined
      }
      lane_unlink: {
        Args: { p_channel: string; p_lane: string }
        Returns: undefined
      }
      lane_unplace: { Args: { p_placements: string[] }; Returns: number }
      lane_update: {
        Args: { p_lane: string; p_name?: string; p_rule?: Json }
        Returns: undefined
      }
      log_admission_refusal: {
        Args: { p_email: string; p_reason: string }
        Returns: undefined
      }
      mail_attachment_record_scan: {
        Args: { p_attachment_id: string; p_status: string }
        Returns: undefined
      }
      mail_attachments_to_rescan: {
        Args: { p_limit?: number }
        Returns: {
          id: string
          mime_type: string
          storage_path: string
        }[]
      }
      mail_folder_map_reparenter: {
        Args: {
          p_account_id: string
          p_ancien_prefixe: string
          p_nouveau_prefixe: string
        }
        Returns: number
      }
      mail_inbound_account_credentials: {
        Args: { p_account_id: string }
        Returns: {
          account_id: string
          imap_host: string
          imap_port: number
          imap_security: string
          imap_username: string
          password: string
          workspace_id: string
        }[]
      }
      mail_inbound_account_record_check: {
        Args: { p_account_id: string; p_error?: string; p_status: string }
        Returns: string
      }
      mail_inbound_account_record_poll_failure: {
        Args: { p_account_id: string; p_error: string }
        Returns: undefined
      }
      mail_inbound_account_record_sync: {
        Args: { p_account_id: string }
        Returns: string
      }
      mail_messages_to_purge: {
        Args: { p_limit?: number }
        Returns: {
          message_id: string
          storage_paths: string[]
        }[]
      }
      mail_outbound_identity_credentials: {
        Args: { p_identity_id: string }
        Returns: {
          from_address: string
          identity_id: string
          password: string
          smtp_host: string
          smtp_port: number
          smtp_security: string
          smtp_username: string
          workspace_id: string
        }[]
      }
      mail_outbound_identity_record_check: {
        Args: { p_error?: string; p_identity_id: string; p_status: string }
        Returns: string
      }
      mail_template_variables: { Args: never; Returns: string[] }
      mail_template_variables_espace: {
        Args: { p_workspace: string }
        Returns: {
          label: string
          name: string
        }[]
      }
      mailbox_trash_permitted: {
        Args: { "": Database["public"]["Tables"]["mail_messages"]["Row"] }
        Returns: {
          error: true
        } & "the function public.mailbox_trash_permitted with parameter or with a single unnamed json/jsonb parameter, but no matches were found in the schema cache"
      }
      mark_message_unread: { Args: { p_message_id: string }; Returns: boolean }
      mark_messages_read: { Args: { p_message_ids: string[] }; Returns: number }
      marquer_envoi_echoue: {
        Args: { p_code: string; p_outbox_id: string }
        Returns: undefined
      }
      marquer_envoi_reussi: {
        Args: {
          p_outbox_id: string
          p_pieces?: Json
          p_references?: string[]
          p_rfc822_message_id: string
        }
        Returns: string
      }
      marquer_message_range: {
        Args: { p_message_id: string }
        Returns: undefined
      }
      mcp_account: { Args: { p_sub: string }; Returns: Json }
      mcp_account_state: {
        Args: { p_admin_lelabs?: boolean; p_sub: string }
        Returns: Json
      }
      mcp_is_allowed: {
        Args: { p_action: string; p_family: string; p_ws: string }
        Returns: boolean
      }
      mcp_list_accounts: {
        Args: { p_limit?: number }
        Returns: {
          email: string
          first_connected_at: string
          has_profile: boolean
          last_active_at: string
          name: string
          open_workspaces: number
          sub: string
          superadmin: boolean
        }[]
      }
      mcp_list_calls: {
        Args: {
          p_before?: number
          p_limit?: number
          p_outcome?: string
          p_sub?: string
        }
        Returns: {
          created_at: string
          duration_ms: number
          id: number
          name: string
          outcome: string
          sub: string
          tool: string
          workspace_id: string
          workspace_name: string
        }[]
      }
      mcp_log_call: {
        Args: {
          p_duration_ms: number
          p_outcome: string
          p_sub: string
          p_tool: string
          p_ws: string
        }
        Returns: undefined
      }
      mcp_register_account: {
        Args: {
          p_admin_lelabs?: boolean
          p_email: string
          p_initial_superadmins?: string[]
          p_name: string
          p_sub: string
        }
        Returns: Json
      }
      mcp_set_grants: {
        Args: { p_grants: Json; p_sub: string; p_ws: string }
        Returns: undefined
      }
      mentionnables: {
        Args: { card_id: string }
        Returns: {
          avatar_url: string
          full_name: string
          profile_id: string
        }[]
      }
      messages_a_ranger: {
        Args: { p_account_id: string }
        Returns: {
          card_id: string
          folder: string
          message_id: string
          uid: number
        }[]
      }
      mon_role_espace: { Args: { ws: string }; Returns: string }
      move_card: {
        Args: { comment?: string; p_placement: string; to_step_id: string }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      move_card_to_channel: {
        Args: {
          discard_field_values?: boolean
          p_placement: string
          to_channel_id: string
          to_step_id?: string
        }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      move_track: {
        Args: {
          p_confirm_name: string
          p_target_workspace_id: string
          p_track_id: string
        }
        Returns: Json
      }
      occupation_du_workflow: { Args: { p_workflow: string }; Returns: Json }
      open_server_session: {
        Args: {
          p_admin_lelabs?: boolean
          p_email: string
          p_expires_at: string
          p_fingerprint: string
          p_initial_superadmins?: string[]
          p_name: string
          p_refresh_token: string
          p_sub: string
        }
        Returns: Json
      }
      open_sso_session: {
        Args: {
          p_admin_lelabs?: boolean
          p_email: string
          p_name: string
          p_sub: string
        }
        Returns: Json
      }
      organization_list: {
        Args: {
          p_category_ids?: string[]
          p_descending?: boolean
          p_limit?: number
          p_offset?: number
          p_revenues?: string
          p_search?: string
          p_sort?: string
          p_track_ids?: string[]
          p_workspace_id?: string
          p_workspace_ids?: string[]
        }
        Returns: {
          contacts: number
          domain: string
          has_revenues: boolean
          id: string
          name: string
          total_count: number
          website: string
          workspace_id: string
        }[]
      }
      organization_revenue_totals: {
        Args: { p_organization_id?: string }
        Returns: {
          actual_total: number
          cards: number
          currency: string
          estimated_total: number
          lines_without_actual: number
          organization_id: string
          revenue_lines: number
          shared_cards: number
        }[]
      }
      organization_tracks: {
        Args: { p_organization_ids: string[] }
        Returns: {
          color: string
          icon: string
          name: string
          organization_id: string
          slug: string
          track_id: string
        }[]
      }
      outbox_gestes_permis: {
        Args: { p_envoi: Database["public"]["Tables"]["mail_outbox"]["Row"] }
        Returns: boolean
      }
      plan_card_remapping: {
        Args: {
          card_limit?: number
          step_overrides?: Json
          target_version_id: string
        }
        Returns: Json
      }
      platform_connector_instructions: {
        Args: never
        Returns: {
          base: string
          base_published_at: string
          body: string
          updated_at: string
          updated_by_name: string
        }[]
      }
      platform_create_invitation: {
        Args: { p_email: string; p_role: string; p_ws: string }
        Returns: undefined
      }
      platform_create_workspace: {
        Args: { p_inbound_domain?: string; p_name: string; p_slug: string }
        Returns: string
      }
      platform_delete_workspace: {
        Args: { p_confirm_slug: string; p_id: string }
        Returns: undefined
      }
      platform_list_events: {
        Args: { p_before?: number; p_limit?: number }
        Returns: {
          action: string
          actor_name: string
          created_at: string
          details: Json
          id: number
          workspace_id: string
        }[]
      }
      platform_list_invitations: {
        Args: { p_ws: string }
        Returns: {
          created_at: string
          email: string
          first_refused_at: string
          invited_by_name: string
          last_refused_at: string
          refusal_count: number
          refusal_reason: string
          role: string
        }[]
      }
      platform_list_members: {
        Args: { p_ws: string }
        Returns: {
          created_at: string
          name: string
          role: string
          superadmin: boolean
          user_id: string
        }[]
      }
      platform_list_profiles: {
        Args: { p_limit?: number; p_search?: string }
        Returns: {
          created_at: string
          id: string
          name: string
          superadmin: boolean
          workspaces: number
        }[]
      }
      platform_list_superadmins: {
        Args: never
        Returns: {
          granted_at: string
          granted_by_name: string
          name: string
          sub: string
        }[]
      }
      platform_list_tracks: {
        Args: { p_ws: string }
        Returns: {
          cards: number
          channels: number
          id: string
          name: string
          slug: string
          trashed: boolean
        }[]
      }
      platform_list_users: {
        Args: { p_limit?: number; p_search?: string }
        Returns: {
          created_at: string
          id: string
          mcp_last_active_at: string
          name: string
          superadmin: boolean
          workspaces: Json
        }[]
      }
      platform_list_workspaces: {
        Args: never
        Returns: {
          administrators: number
          card_address_prefix: string
          card_addresses_to_regenerate: number
          created_at: string
          id: string
          inbound_domain: string
          invitations: number
          members: number
          name: string
          slug: string
        }[]
      }
      platform_regenerate_card_addresses: {
        Args: { p_workspace_id: string }
        Returns: number
      }
      platform_remove_invitation: {
        Args: { p_email: string; p_ws: string }
        Returns: undefined
      }
      platform_remove_member: {
        Args: { p_user: string; p_ws: string }
        Returns: undefined
      }
      platform_set_connector_instructions: {
        Args: { p_body: string }
        Returns: undefined
      }
      platform_set_member: {
        Args: { p_role: string; p_user: string; p_ws: string }
        Returns: undefined
      }
      platform_set_superadmin: {
        Args: { p_active: boolean; p_user: string }
        Returns: undefined
      }
      platform_update_workspace: {
        Args: {
          p_card_address_prefix?: string
          p_id: string
          p_inbound_domain: string
          p_name: string
        }
        Returns: undefined
      }
      prepare_email: {
        Args: {
          p_attachments?: Json
          p_bcc?: string[]
          p_body_text: string
          p_card_id: string
          p_cc?: string[]
          p_identity_id?: string
          p_in_reply_to_message_id?: string
          p_subject?: string
          p_to: string[]
        }
        Returns: string
      }
      preview_common_field_requirement: {
        Args: { p_common_field_id: string; p_transition_id: string }
        Returns: {
          at_entry: number
        }[]
      }
      previsualiser_exigence: {
        Args: {
          p_field_id: string
          p_step_id?: string
          p_transition_id?: string
        }
        Returns: {
          a_l_entree: number
          sur_place: number
        }[]
      }
      publish_workflow_version: {
        Args: { note?: string; target_workflow_id: string }
        Returns: {
          composition: Json
          composition_fingerprint: string
          id: string
          note: string | null
          published_at: string
          published_by: string | null
          version_number: number
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "workflow_versions"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      purge_mail_message: { Args: { p_message_id: string }; Returns: boolean }
      queue_outbound_email: {
        Args: {
          p_attachments?: Json
          p_bcc?: string[]
          p_body_text?: string
          p_card_id: string
          p_cc?: string[]
          p_identity_id: string
          p_in_reply_to_message_id?: string
          p_subject?: string
          p_to: string[]
        }
        Returns: string
      }
      read_server_session: {
        Args: { p_fingerprint: string }
        Returns: {
          refresh_token: string
          sub: string
        }[]
      }
      reassign_trashed_track_cost: {
        Args: { p_budget: string; p_cost: string; p_occurrence?: string }
        Returns: undefined
      }
      recette_saisissable: {
        Args: { ligne: Database["public"]["Tables"]["card_revenues"]["Row"] }
        Returns: boolean
      }
      recherche_globale: {
        Args: { p_limite?: number; p_terme: string }
        Returns: {
          extrait: string
          id: string
          objet: string
          rang: number
          sous_titre: string
          titre: string
          workspace_id: string
        }[]
      }
      record_attachment_text: {
        Args: {
          p_attachment: string
          p_status: string
          p_text?: string
          p_truncated?: boolean
        }
        Returns: string
      }
      record_label_evaluation: {
        Args: { p_error: string; p_label_ids: string[]; p_message_id: string }
        Returns: undefined
      }
      record_webhook_attempt: {
        Args: { p_delivery: string; p_error?: string; p_status_code: number }
        Returns: string
      }
      redeliver_webhook: { Args: { p_delivery: string }; Returns: string }
      reel_saisissable: {
        Args: { ligne: Database["public"]["Tables"]["card_costs"]["Row"] }
        Returns: boolean
      }
      release_label_pass: { Args: never; Returns: undefined }
      remove_message_transfer: {
        Args: { p_message_id: string; p_recipient_id: string }
        Returns: boolean
      }
      render_mail_template_sample: {
        Args: { p_template_id: string }
        Returns: {
          body_text: string
          identity_is_sample: boolean
          signature_text: string
          subject: string
        }[]
      }
      rendre_modele_email: {
        Args: {
          p_card_id: string
          p_contact_id?: string
          p_identity_id?: string
          p_placement_id?: string
          p_template_id: string
        }
        Returns: {
          body_text: string
          subject: string
          variables_nulles: string[]
        }[]
      }
      renew_server_session: {
        Args: {
          p_admin_lelabs?: boolean
          p_email: string
          p_expires_at: string
          p_fingerprint: string
          p_initial_superadmins?: string[]
          p_name: string
          p_refresh_token: string
          p_sub: string
        }
        Returns: Json
      }
      rentabilite_affaires: {
        Args: { p_card?: string; p_debut?: string; p_fin?: string }
        Returns: {
          archivee: boolean
          card_id: string
          channel_id: string
          couts_prevus: number
          couts_reels: number
          currency: string
          lignes_cout: number
          lignes_cout_sans_reel: number
          lignes_recette: number
          lignes_recette_sans_reel: number
          minutes: number
          minutes_non_valorisees: number
          node_kind: string
          personnel: number
          recettes_prevues: number
          recettes_reelles: number
          shared: boolean
          track_id: string
          workspace_id: string
        }[]
      }
      reorder_channels: {
        Args: { p_channel_ids: string[]; p_track_id: string }
        Returns: number
      }
      reordonner_paliers_sequence: {
        Args: { p_paliers: string[]; p_sequence_id: string }
        Returns: number
      }
      reprendre_envois_orphelins: {
        Args: { p_seuil_minutes?: number }
        Returns: number
      }
      reprogrammer_envoi: {
        Args: { p_code: string; p_delai_secondes: number; p_outbox_id: string }
        Returns: number
      }
      request_label_evaluation: {
        Args: { p_message_id: string }
        Returns: undefined
      }
      reserver_envois: {
        Args: { p_limite?: number }
        Returns: {
          attachments: Json
          attempts: number
          bcc_addrs: string[]
          body_text: string
          card_id: string
          cc_addrs: string[]
          from_address: string
          identity_id: string
          in_reply_to: string
          outbox_id: string
          references_ids: string[]
          reply_to: string
          smtp_host: string
          smtp_port: number
          smtp_security: string
          smtp_username: string
          subject: string
          to_addrs: string[]
        }[]
      }
      restore_message: { Args: { p_message_id: string }; Returns: Json }
      restore_workflow_version: {
        Args: {
          expected_live_fingerprint?: string
          step_overrides?: Json
          target_version_id: string
        }
        Returns: Json
      }
      retry_outbound_email: { Args: { p_outbox_id: string }; Returns: string }
      rotate_webhook_secret: { Args: { p_endpoint: string }; Returns: string }
      save_card_as_template: {
        Args: { p_name: string; p_placement: string }
        Returns: string
      }
      search_hidden_mail_counts: {
        Args: { p_terme: string }
        Returns: {
          label_id: string
          label_name: string
          mail_count: number
          workspace_id: string
          workspace_name: string
        }[]
      }
      send_email_draft: {
        Args: {
          p_attachments?: Json
          p_bcc?: string[]
          p_body_text: string
          p_cc?: string[]
          p_draft_id: string
          p_identity_id: string
          p_subject?: string
          p_to: string[]
        }
        Returns: string
      }
      set_default_workflow: {
        Args: { p_workflow: string }
        Returns: {
          archived_at: string | null
          created_at: string
          derived_at: string | null
          derived_from_workflow_id: string | null
          id: string
          is_default: boolean
          name: string
          scope: string
          source_composition_fingerprint: string | null
          track_id: string | null
          updated_at: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "workflows"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      set_message_label: {
        Args: { p_applied: boolean; p_label_id: string; p_message_id: string }
        Returns: undefined
      }
      snooze_card: {
        Args: { p_placement: string; until: string }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      snooze_thread: {
        Args: { thread_key: string; until: string; workspace: string }
        Returns: {
          created_at: string
          snoozed_by: string | null
          snoozed_until: string
          thread_key: string
          updated_at: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "mail_thread_snoozes"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      track_current_address: {
        Args: { p_track_slug: string; p_workspace_slug: string }
        Returns: {
          track_slug: string
          workspace_slug: string
        }[]
      }
      track_move_preview: {
        Args: { p_target_workspace_id: string; p_track_id: string }
        Returns: Json
      }
      transfer_message: {
        Args: { p_message_id: string; p_recipient_id: string }
        Returns: boolean
      }
      trash_blocking_costs: {
        Args: { p_track: string }
        Returns: {
          actual_cost: number
          budget_closed: boolean
          budget_id: string
          budget_name: string
          card_id: string
          card_title: string
          cost_id: string
          currency: string
          estimated_cost: number
          label: string
          occurrence_closed: boolean
          occurrence_id: string
          occurrence_label: string
          settled: boolean
        }[]
      }
      trash_move_record: {
        Args: { p_error?: string; p_move_id: string; p_outcome: string }
        Returns: string
      }
      trash_moves_to_process: {
        Args: { p_limit?: number }
        Returns: {
          account_id: string
          attempts: number
          folder: string
          message_id: string
          move_id: string
          uid: number
        }[]
      }
      trash_retention_days: { Args: never; Returns: number }
      trashed_message_workspace: {
        Args: { p_message_id: string }
        Returns: string
      }
      trashed_messages: {
        Args: { p_workspace_id: string }
        Returns: {
          can_restore: boolean
          card_id: string
          deleted_at: string
          deleted_by: string
          deleted_by_name: string
          from_address: string
          from_name: string
          last_move_error: string
          message_id: string
          moves_done: number
          moves_failed: number
          moves_pending: number
          purge_at: string
          subject: string
        }[]
      }
      unblock_sender: {
        Args: { p_address: string; p_workspace_id: string }
        Returns: boolean
      }
      unclassify_message: { Args: { p_message_id: string }; Returns: string }
      upsert_mail_inbound_account: {
        Args: {
          p_backfill_months?: number
          p_folder_style?: string
          p_imap_host: string
          p_imap_port: number
          p_imap_security: string
          p_imap_username: string
          p_label: string
          p_owner_id?: string
          p_password?: string
          p_watch_folders?: string[]
          p_workspace_id: string
        }
        Returns: string
      }
      upsert_mail_outbound_identity: {
        Args: {
          p_daily_quota?: number
          p_daily_quota_set?: boolean
          p_from_address: string
          p_from_name?: string
          p_is_default?: boolean
          p_label: string
          p_owner_id?: string
          p_password?: string
          p_signature_text?: string
          p_smtp_host: string
          p_smtp_port: number
          p_smtp_security: string
          p_smtp_username: string
          p_workspace_id: string
        }
        Returns: string
      }
      valued_time: {
        Args: {
          p_card?: string
          p_from: string
          p_profile?: string
          p_to: string
          p_track?: string
        }
        Returns: {
          amount: number
          card_id: string
          channel_id: string
          currency: string
          minutes: number
          profile_id: string
          shared: boolean
          track_id: string
          workspace_id: string
        }[]
      }
      verify_label_dispatch: { Args: { p_secret: string }; Returns: boolean }
      verify_webhook_dispatch: { Args: { p_secret: string }; Returns: boolean }
      wake_card: {
        Args: { p_placement: string }
        Returns: {
          amount: number | null
          archived_at: string | null
          card_id: string
          channel_id: string
          created_at: string
          created_by: string | null
          current_step_id: string
          entered_step_at: string
          health_score: number | null
          id: string
          next_action: string | null
          next_action_at: string | null
          owner_id: string | null
          position: number
          probability_override: number | null
          snoozed_until: string | null
          updated_at: string
          workflow_id: string
          workspace_id: string
        }
        SetofOptions: {
          from: "*"
          to: "card_placements"
          isOneToOne: true
          isSetofReturn: false
        }
      }
      wake_thread: {
        Args: { thread_key: string; workspace: string }
        Returns: boolean
      }
      workflow_proposal: { Args: { p_workflow: string }; Returns: Json }
      workspace_set_timezone: {
        Args: { p_timezone: string; p_workspace_id: string }
        Returns: undefined
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
