export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.2"
  }
  public: {
    Tables: {
      anchors: {
        Row: {
          conversation_id: string | null
          created_at: string
          embedding: string | null
          id: string
          kind: string
          source_id: string | null
          summary: string
          title: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          conversation_id?: string | null
          created_at?: string
          embedding?: string | null
          id?: string
          kind: string
          source_id?: string | null
          summary?: string
          title: string
          user_id?: string
        }
        Update: {
          conversation_id?: string | null
          created_at?: string
          embedding?: string | null
          id?: string
          kind?: string
          source_id?: string | null
          summary?: string
          title?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "anchors_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "anchors_source_id_fkey"
            columns: ["source_id"]
            isOneToOne: false
            referencedRelation: "sources"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "anchors_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      concepts: {
        Row: {
          aliases: string[]
          ask_question: string | null
          canonical_name: string
          created_at: string
          definition_line: string
          embedding: string | null
          enrich_started_at: string | null
          enrich_status: string
          explanation: string | null
          id: string
          last_strong_at: string | null
          next_review_at: string | null
          review_step: number | null
          state: string
          times_heard: number
          unsure: boolean
          user_id: string
        }
        ComputedFields: never
        Insert: {
          aliases?: string[]
          ask_question?: string | null
          canonical_name: string
          created_at?: string
          definition_line: string
          embedding?: string | null
          enrich_started_at?: string | null
          enrich_status?: string
          explanation?: string | null
          id?: string
          last_strong_at?: string | null
          next_review_at?: string | null
          review_step?: number | null
          state?: string
          times_heard?: number
          unsure?: boolean
          user_id?: string
        }
        Update: {
          aliases?: string[]
          ask_question?: string | null
          canonical_name?: string
          created_at?: string
          definition_line?: string
          embedding?: string | null
          enrich_started_at?: string | null
          enrich_status?: string
          explanation?: string | null
          id?: string
          last_strong_at?: string | null
          next_review_at?: string | null
          review_step?: number | null
          state?: string
          times_heard?: number
          unsure?: boolean
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "concepts_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      connections: {
        Row: {
          concept_id: string
          created_at: string
          id: string
          rating: number | null
          reason: string
          target_anchor_id: string | null
          target_concept_id: string | null
          target_label: string
          type: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          concept_id: string
          created_at?: string
          id?: string
          rating?: number | null
          reason: string
          target_anchor_id?: string | null
          target_concept_id?: string | null
          target_label: string
          type: string
          user_id?: string
        }
        Update: {
          concept_id?: string
          created_at?: string
          id?: string
          rating?: number | null
          reason?: string
          target_anchor_id?: string | null
          target_concept_id?: string | null
          target_label?: string
          type?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "connections_concept_id_fkey"
            columns: ["concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "connections_target_anchor_id_fkey"
            columns: ["target_anchor_id"]
            isOneToOne: false
            referencedRelation: "anchors"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "connections_target_concept_id_fkey"
            columns: ["target_concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "connections_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      conversations: {
        Row: {
          candidates: Json | null
          company: string | null
          created_at: string
          happened_at: string | null
          id: string
          input_type: string
          person_name: string | null
          pipeline_error: string | null
          pipeline_started_at: string | null
          pipeline_status: string
          prompt_versions: NonNullable<Json>
          raw_text: string
          role: string | null
          user_id: string
        }
        ComputedFields: never
        Insert: {
          candidates?: Json | null
          company?: string | null
          created_at?: string
          happened_at?: string | null
          id?: string
          input_type: string
          person_name?: string | null
          pipeline_error?: string | null
          pipeline_started_at?: string | null
          pipeline_status?: string
          prompt_versions?: NonNullable<Json>
          raw_text: string
          role?: string | null
          user_id?: string
        }
        Update: {
          candidates?: Json | null
          company?: string | null
          created_at?: string
          happened_at?: string | null
          id?: string
          input_type?: string
          person_name?: string | null
          pipeline_error?: string | null
          pipeline_started_at?: string | null
          pipeline_status?: string
          prompt_versions?: NonNullable<Json>
          raw_text?: string
          role?: string | null
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "conversations_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      events: {
        Row: {
          created_at: string
          id: string
          name: string
          props: NonNullable<Json>
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          name: string
          props?: NonNullable<Json>
          user_id?: string
        }
        Update: {
          created_at?: string
          id?: string
          name?: string
          props?: NonNullable<Json>
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "events_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      llm_calls: {
        Row: {
          attempt: number
          concept_id: string | null
          conversation_id: string | null
          created_at: string
          error: string | null
          id: string
          input_tokens: number | null
          latency_ms: number
          model: string
          output_tokens: number | null
          prompt_id: string | null
          prompt_version: number | null
          schema_ok: boolean | null
          task: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          attempt?: number
          concept_id?: string | null
          conversation_id?: string | null
          created_at?: string
          error?: string | null
          id?: string
          input_tokens?: number | null
          latency_ms: number
          model: string
          output_tokens?: number | null
          prompt_id?: string | null
          prompt_version?: number | null
          schema_ok?: boolean | null
          task: string
          user_id?: string
        }
        Update: {
          attempt?: number
          concept_id?: string | null
          conversation_id?: string | null
          created_at?: string
          error?: string | null
          id?: string
          input_tokens?: number | null
          latency_ms?: number
          model?: string
          output_tokens?: number | null
          prompt_id?: string | null
          prompt_version?: number | null
          schema_ok?: boolean | null
          task?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "llm_calls_concept_id_fkey"
            columns: ["concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "llm_calls_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "llm_calls_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      mentions: {
        Row: {
          concept_id: string
          conversation_id: string
          created_at: string
          familiarity: string
          id: string
          quote: string | null
          user_id: string
          why_it_came_up: string
        }
        ComputedFields: never
        Insert: {
          concept_id: string
          conversation_id: string
          created_at?: string
          familiarity: string
          id?: string
          quote?: string | null
          user_id?: string
          why_it_came_up: string
        }
        Update: {
          concept_id?: string
          conversation_id?: string
          created_at?: string
          familiarity?: string
          id?: string
          quote?: string | null
          user_id?: string
          why_it_came_up?: string
        }
        Relationships: [
          {
            foreignKeyName: "mentions_concept_id_fkey"
            columns: ["concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mentions_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "mentions_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      merges: {
        Row: {
          conversation_id: string | null
          created_at: string
          id: string
          kept_concept_id: string
          merged_concept_id: string | null
          merged_name: string
          method: string
          similarity: number | null
          user_id: string
        }
        ComputedFields: never
        Insert: {
          conversation_id?: string | null
          created_at?: string
          id?: string
          kept_concept_id: string
          merged_concept_id?: string | null
          merged_name: string
          method: string
          similarity?: number | null
          user_id?: string
        }
        Update: {
          conversation_id?: string | null
          created_at?: string
          id?: string
          kept_concept_id?: string
          merged_concept_id?: string | null
          merged_name?: string
          method?: string
          similarity?: number | null
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "merges_conversation_id_fkey"
            columns: ["conversation_id"]
            isOneToOne: false
            referencedRelation: "conversations"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "merges_kept_concept_id_fkey"
            columns: ["kept_concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "merges_merged_concept_id_fkey"
            columns: ["merged_concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "merges_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      reviews: {
        Row: {
          attempt_text: string
          concept_id: string
          created_at: string
          feedback: string
          id: string
          kind: string
          missing: string[]
          rubric_scores: NonNullable<Json>
          total_score: number
          user_id: string
        }
        ComputedFields: never
        Insert: {
          attempt_text: string
          concept_id: string
          created_at?: string
          feedback: string
          id?: string
          kind: string
          missing?: string[]
          rubric_scores: NonNullable<Json>
          total_score: number
          user_id?: string
        }
        Update: {
          attempt_text?: string
          concept_id?: string
          created_at?: string
          feedback?: string
          id?: string
          kind?: string
          missing?: string[]
          rubric_scores?: NonNullable<Json>
          total_score?: number
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "reviews_concept_id_fkey"
            columns: ["concept_id"]
            isOneToOne: false
            referencedRelation: "concepts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "reviews_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      sources: {
        Row: {
          created_at: string
          id: string
          raw_text: string
          status: string
          type: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          raw_text: string
          status?: string
          type: string
          user_id?: string
        }
        Update: {
          created_at?: string
          id?: string
          raw_text?: string
          status?: string
          type?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "sources_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "users"
            referencedColumns: ["id"]
          },
        ]
      }
      users: {
        Row: {
          created_at: string
          email: string
          goals: string | null
          id: string
          name: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          email: string
          goals?: string | null
          id: string
          name?: string | null
        }
        Update: {
          created_at?: string
          email?: string
          goals?: string | null
          id?: string
          name?: string | null
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      claim_concept_enrich: { Args: { p_id: string }; Returns: boolean }
      claim_confirm: { Args: { p_id: string }; Returns: boolean }
      claim_conversation: { Args: { p_id: string }; Returns: boolean }
      delete_conversation: { Args: { p_id: string }; Returns: undefined }
      match_anchors: {
        Args: { match_count?: number; query_embedding: string }
        Returns: {
          id: string
          kind: string
          similarity: number
          summary: string
          title: string
        }[]
      }
      match_concepts: {
        Args: {
          exclude_id?: string
          match_count?: number
          query_embedding: string
        }
        Returns: {
          canonical_name: string
          definition_line: string
          id: string
          similarity: number
          state: string
        }[]
      }
      record_concept_heard: {
        Args: { p_aliases: string[]; p_id: string }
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
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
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
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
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
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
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
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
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
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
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
