'use client'

export function DeleteButton({ what }: { what: string }) {
  return (
    <button
      type="submit"
      onClick={(e) => {
        if (!confirm(`Delete the record for ${what}?\n\nThis removes it from the list; the deletion is kept in the change history and in git.`)) e.preventDefault()
      }}
      className="rounded-lg border border-red-200 bg-white px-3 py-1.5 text-sm text-red-700 hover:bg-red-50"
    >
      Delete
    </button>
  )
}
