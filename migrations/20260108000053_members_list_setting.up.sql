-- Add setting to enable/disable members list
INSERT INTO settings (key, value, value_type, description, category, is_public, updated_at)
VALUES (
    'members_list_enabled',
    'true',
    'bool',
    'Enable the public members list page',
    'features',
    false,
    NOW()
) ON CONFLICT (key) DO NOTHING;
