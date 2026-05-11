   -- Lógica de invitaciones de Family Group
    WITH owners AS (
        SELECT invitation_link, SAFE_CAST(user_created AS STRING) user_id_owner, SAFE_CAST(user_received AS STRING) user_id_member, invitation_Status, accepted_at, deleted_at
        FROM `peya-bi-tools-pro.il_core.fact_family_group_invitations`
        WHERE invitation_status IN ('ACCEPTED','DELETED')
        AND INVITE_TYPE = 'owner'
    ),
    members AS (
        SELECT invitation_link, SAFE_CAST(user_received AS STRING) user_id_owner, SAFE_CAST(user_created AS STRING) user_id_member, invitation_Status, accepted_at, deleted_at
        FROM `peya-bi-tools-pro.il_core.fact_family_group_invitations`
        WHERE invitation_status IN ('ACCEPTED','DELETED')
        AND INVITE_TYPE = 'member'
    )
    SELECT DISTINCT *
    FROM owners
    UNION ALL
    SELECT DISTINCT *
    FROM members
),
-- Usuarios Plus activos en el mes de actividad actual
plus_current_month AS (
    SELECT DISTINCT SAFE_CAST(user_id AS STRING) as user_id
    FROM `peya-bi-tools-pro.il_loyalty.loyalty_user_monthly_status`
    WHERE activity_month = DATE_TRUNC(CURRENT_DATE(), MONTH)
      AND status = 'active'
)


SELECT
    COUNT(DISTINCT b.user_id_owner) AS total_owners,
    COUNT(DISTINCT CASE WHEN p_owner.user_id IS NOT NULL THEN b.user_id_owner END) AS plus_owners,
    ROUND(SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN p_owner.user_id IS NOT NULL THEN b.user_id_owner END), COUNT(DISTINCT b.user_id_owner)) * 100, 2) || '%' AS pct_owners_plus,
   
    COUNT(DISTINCT b.user_id_member) AS total_members,
    COUNT(DISTINCT CASE WHEN p_member.user_id IS NOT NULL THEN b.user_id_member END) AS plus_members,
    ROUND(SAFE_DIVIDE(COUNT(DISTINCT CASE WHEN p_member.user_id IS NOT NULL THEN b.user_id_member END), COUNT(DISTINCT b.user_id_member)) * 100, 2) || '%' AS pct_members_plus
FROM BASE b
LEFT JOIN plus_current_month p_owner ON b.user_id_owner = p_owner.user_id
LEFT JOIN plus_current_month p_member ON b.user_id_member = p_member.user_id
WHERE b.invitation_Status = 'ACCEPTED'
