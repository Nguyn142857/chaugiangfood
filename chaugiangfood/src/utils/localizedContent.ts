export function localizedText(
  locale: string,
  values: {
    vi?: string | null
    en?: string | null
    zh?: string | null
  }
): string {
  const selected = values[locale as 'vi' | 'en' | 'zh']
  return selected || values.en || values.vi || values.zh || ''
}
