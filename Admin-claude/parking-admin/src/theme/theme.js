import { createTheme } from '@mui/material/styles';

/**
 * Design tokens
 * ---------------------------------------------------------------------
 * Palette is built around two domain cues:
 *  - "signalBlue"  -> operational / trust color used across the app chrome
 *  - "barrierAmber"-> the amber/black stripe of a physical boom-gate arm,
 *                     used sparingly as the single accent (CTAs, focus, the
 *                     gate motif on the login screen)
 *
 * Typography pairs a geometric display face (Space Grotesk) for headings
 * with Inter for body copy, and JetBrains Mono for tabular / code-like data
 * such as plate numbers, employee codes and parking-lot codes elsewhere in
 * the app. This mirrors how a real vehicle plate or ticket stub reads.
 */

export const tokens = {
  navy: '#0B1220',
  navySurface: '#111B2E',
  signalBlue: '#2451B0',
  signalBlueDark: '#1B3D8A',
  barrierAmber: '#F2A93C',
  success: '#1E9E6B',
  danger: '#DC3545',
  bgDefault: '#F5F6F8',
  bgPaper: '#FFFFFF',
  textPrimary: '#111827',
  textSecondary: '#5B6472',
  divider: '#E4E7EC',
};

const theme = createTheme({
  palette: {
    mode: 'light',
    primary: {
      main: tokens.signalBlue,
      dark: tokens.signalBlueDark,
      light: '#5B7CD1',
      contrastText: '#FFFFFF',
    },
    secondary: {
      main: tokens.barrierAmber,
      contrastText: tokens.navy,
    },
    success: { main: tokens.success },
    error: { main: tokens.danger },
    warning: { main: tokens.barrierAmber },
    background: {
      default: tokens.bgDefault,
      paper: tokens.bgPaper,
    },
    text: {
      primary: tokens.textPrimary,
      secondary: tokens.textSecondary,
    },
    divider: tokens.divider,
    navy: {
      main: tokens.navy,
      surface: tokens.navySurface,
    },
  },
  shape: {
    borderRadius: 12,
  },
  typography: {
    fontFamily: '"Inter", "Helvetica", "Arial", sans-serif',
    h1: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 700 },
    h2: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 700 },
    h3: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    h4: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    h5: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    h6: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    subtitle1: { fontWeight: 500 },
    subtitle2: { fontWeight: 500 },
    button: { fontWeight: 600, textTransform: 'none' },
    caption: { color: tokens.textSecondary },
  },
  shadows: [
    'none',
    '0px 1px 2px rgba(16, 24, 40, 0.06)',
    '0px 1px 3px rgba(16, 24, 40, 0.08)',
    '0px 2px 6px rgba(16, 24, 40, 0.08)',
    '0px 4px 10px rgba(16, 24, 40, 0.08)',
    '0px 6px 14px rgba(16, 24, 40, 0.09)',
    ...Array(19).fill('0px 8px 20px rgba(16, 24, 40, 0.10)'),
  ],
  components: {
    MuiCssBaseline: {
      styleOverrides: {
        body: {
          backgroundColor: tokens.bgDefault,
        },
        '@media (prefers-reduced-motion: reduce)': {
          '*': {
            animationDuration: '0.01ms !important',
            animationIterationCount: '1 !important',
            transitionDuration: '0.01ms !important',
          },
        },
      },
    },
    MuiButton: {
      defaultProps: { disableElevation: true },
      styleOverrides: {
        root: {
          borderRadius: 10,
          paddingTop: 9,
          paddingBottom: 9,
          paddingLeft: 18,
          paddingRight: 18,
        },
      },
    },
    MuiPaper: {
      styleOverrides: {
        root: {
          backgroundImage: 'none',
        },
        rounded: {
          borderRadius: 14,
        },
      },
    },
    MuiCard: {
      styleOverrides: {
        root: {
          borderRadius: 14,
          border: `1px solid ${tokens.divider}`,
        },
      },
    },
    MuiTextField: {
      defaultProps: {
        variant: 'outlined',
      },
    },
    MuiOutlinedInput: {
      styleOverrides: {
        root: {
          borderRadius: 10,
          backgroundColor: '#FFFFFF',
        },
      },
    },
    MuiChip: {
      styleOverrides: {
        root: {
          fontWeight: 600,
          borderRadius: 8,
        },
      },
    },
  },
});

export default theme;
