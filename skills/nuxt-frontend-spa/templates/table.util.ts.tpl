type HideBelowBreakpoint = 'sm' | 'md' | 'lg'

const HIDE_BELOW_CLASS: Record<HideBelowBreakpoint, string> = {
  sm: 'max-sm:hidden',
  md: 'max-md:hidden',
  lg: 'max-lg:hidden'
}

// UTable column `meta` that hides header and cells below a breakpoint.
export function hideBelow(breakpoint: HideBelowBreakpoint) {
  const hidden = HIDE_BELOW_CLASS[breakpoint]

  return { class: { th: hidden, td: hidden } }
}
