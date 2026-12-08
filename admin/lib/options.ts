import { PLATFORMS, PLATFORM_LABELS, STATUSES, STATUS_LABELS, TRACKS, TRACK_LABELS } from './releases'

export const platformOptions = PLATFORMS.map((value) => ({ value, label: PLATFORM_LABELS[value] }))
export const trackOptions = TRACKS.map((value) => ({ value, label: TRACK_LABELS[value] }))
export const statusOptions = STATUSES.map((value) => ({ value, label: STATUS_LABELS[value] }))
