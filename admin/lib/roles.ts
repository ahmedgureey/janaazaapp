export const ROLES = ['owner', 'editor', 'scholar', 'publisher', 'viewer'] as const
export type Role = (typeof ROLES)[number]

export const ROLE_LABELS: Record<Role, string> = {
  owner: 'Owner',
  editor: 'Editor',
  scholar: 'Scholar',
  publisher: 'Publisher',
  viewer: 'Viewer',
}

export const ROLE_DESCRIPTIONS: Record<Role, string> = {
  owner: 'Manages admins, teams and settings',
  editor: 'Writes and edits content drafts',
  scholar: 'Reviews and approves content and versions',
  publisher: 'Publishes, withdraws and rolls back versions',
  viewer: 'Read-only access',
}
