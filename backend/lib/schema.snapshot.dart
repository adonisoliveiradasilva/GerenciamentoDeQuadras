// Generated physical schema. Keep historical copies with their migration.
import 'package:orm/migrate.dart';

final schema = SchemaSnapshot([
  TableSchema(
    "agendamentos",
    namespace: "public",
    columns: [
      Column("id", Codecs.integer, generated: true),
      Column("quadra_id", Codecs.integer),
      Column("cliente_id", Codecs.integer.nullable(), nullable: true),
      Column("convidado_nome", Codecs.text.nullable(), nullable: true),
      Column("convidado_telefone", Codecs.text.nullable(), nullable: true),
      Column("convidado_token", Codecs.text.nullable(), nullable: true),
      Column("data_inicio", Codecs.dateTime),
      Column("data_fim", Codecs.dateTime),
      Column("status", Codecs.text, defaultSql: "'pendente'"),
      Column("valor_total", Codecs.real),
      Column("criado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
      Column("atualizado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
    ],
    primaryKey: ["id"],

    indexes: [
      IndexSchema("agendamentos_quadra_datas", [
        "quadra_id",
        "data_inicio",
        "data_fim",
      ], unique: false),
      IndexSchema("agendamentos_cliente_status", [
        "cliente_id",
        "status",
      ], unique: false),
      IndexSchema("agendamentos_convidado_status", [
        "convidado_token",
        "status",
      ], unique: false),
    ],
    foreignKeys: [
      ForeignKey(
        ["quadra_id"],
        "quadras",
        ["id"],
        onDelete: "RESTRICT",
        targetNamespace: "public",
      ),
      ForeignKey(
        ["cliente_id"],
        "usuarios",
        ["id"],
        onDelete: "RESTRICT",
        targetNamespace: "public",
      ),
    ],
    checks: [
      CheckSchema("agendamentos_inicio_antes_do_fim", "data_inicio < data_fim"),
      CheckSchema(
        "agendamentos_cliente_ou_convidado",
        "cliente_id IS NOT NULL OR (convidado_nome IS NOT NULL AND convidado_telefone IS NOT NULL AND convidado_token IS NOT NULL)",
      ),
    ],
  ),
  TableSchema(
    "horarios_funcionamento",
    namespace: "public",
    columns: [
      Column("id", Codecs.integer, generated: true),
      Column("quadra_id", Codecs.integer),
      Column("dia_semana", Codecs.integer),
      Column("inicio", Codecs.time),
      Column("fim", Codecs.time),
    ],
    primaryKey: ["id"],

    indexes: [
      IndexSchema("horarios_quadra_dia", [
        "quadra_id",
        "dia_semana",
        "inicio",
      ], unique: false),
    ],
    foreignKeys: [
      ForeignKey(
        ["quadra_id"],
        "quadras",
        ["id"],
        onDelete: "CASCADE",
        targetNamespace: "public",
      ),
    ],
    checks: [
      CheckSchema("horarios_dia_valido", "dia_semana BETWEEN 1 AND 7"),
      CheckSchema("horarios_inicio_antes_do_fim", "inicio < fim"),
    ],
  ),
  TableSchema(
    "quadras",
    namespace: "public",
    columns: [
      Column("id", Codecs.integer, generated: true),
      Column("nome", Codecs.text),
      Column("localizacao", Codecs.text),
      Column("descricao", Codecs.text.nullable(), nullable: true),
      Column("duracao_sessao_min", Codecs.integer),
      Column("ativo", Codecs.boolean, defaultSql: "true"),
      Column("criado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
      Column("atualizado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
    ],
    primaryKey: ["id"],

    indexes: [
      IndexSchema("quadras_ativo_nome", ["ativo", "nome"], unique: false),
    ],

    checks: [CheckSchema("quadras_duracao_positiva", "duracao_sessao_min > 0")],
  ),
  TableSchema(
    "tokens_senha",
    namespace: "public",
    columns: [
      Column("id", Codecs.integer, generated: true),
      Column("usuario_id", Codecs.integer),
      Column("token_hash", Codecs.text),
      Column("tipo", Codecs.text),
      Column("expira_em", Codecs.dateTime),
      Column("usado_em", Codecs.dateTime.nullable(), nullable: true),
      Column("criado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
    ],
    primaryKey: ["id"],
    uniqueKeys: [
      ["token_hash"],
    ],
    indexes: [
      IndexSchema("tokens_senha_usuario_tipo", [
        "usuario_id",
        "tipo",
      ], unique: false),
    ],
    foreignKeys: [
      ForeignKey(
        ["usuario_id"],
        "usuarios",
        ["id"],
        onDelete: "CASCADE",
        targetNamespace: "public",
      ),
    ],
  ),
  TableSchema(
    "usuarios",
    namespace: "public",
    columns: [
      Column("id", Codecs.integer, generated: true),
      Column("nome", Codecs.text),
      Column("email", Codecs.text),
      Column("senha_hash", Codecs.text.nullable(), nullable: true),
      Column("telefone", Codecs.text.nullable(), nullable: true),
      Column("data_nascimento", Codecs.date.nullable(), nullable: true),
      Column("perfil", Codecs.text),
      Column("ativo", Codecs.boolean, defaultSql: "true"),
      Column("criado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
      Column("atualizado_em", Codecs.dateTime, defaultSql: "CURRENT_TIMESTAMP"),
    ],
    primaryKey: ["id"],
    uniqueKeys: [
      ["email"],
    ],
    indexes: [
      IndexSchema("usuarios_perfil_nome", ["perfil", "nome"], unique: false),
    ],
  ),
]);
