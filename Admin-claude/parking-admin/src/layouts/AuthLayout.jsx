import { Box, Stack, Typography } from '@mui/material';
import LocalParkingRoundedIcon from '@mui/icons-material/LocalParkingRounded';
import BoomGateIllustration from '../components/common/BoomGateIllustration';

export default function AuthLayout({ children }) {
  return (
    <Box sx={{ display: 'flex', minHeight: '100vh' }}>
      {/* Brand panel - hidden on small screens, this is the one deliberate
          visual moment on an otherwise quiet, utilitarian screen. */}
      <Box
        sx={{
          display: { xs: 'none', md: 'flex' },
          flexDirection: 'column',
          justifyContent: 'space-between',
          width: '46%',
          minWidth: 420,
          bgcolor: 'navy.main',
          color: '#fff',
          p: 6,
        }}
      >
        <Stack direction="row" spacing={1.25} alignItems="center">
          <LocalParkingRoundedIcon sx={{ color: 'secondary.main' }} />
          <Typography variant="h6" sx={{ fontSize: '1.05rem' }}>
            Parking Admin
          </Typography>
        </Stack>

        <Box sx={{ display: 'flex', justifyContent: 'center' }}>
          <BoomGateIllustration />
        </Box>

        <Box>
          <Typography variant="h4" sx={{ maxWidth: 380, lineHeight: 1.25, mb: 1.5 }}>
            Every space, accounted for.
          </Typography>
          <Typography variant="body2" sx={{ color: 'rgba(255,255,255,0.65)', maxWidth: 360 }}>
            Monitor lots, attendants and live sessions across your entire parking network from one console.
          </Typography>
        </Box>
      </Box>

      {/* Form panel */}
      <Box
        sx={{
          flex: 1,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          p: { xs: 3, sm: 6 },
          bgcolor: 'background.default',
        }}
      >
        <Box sx={{ width: '100%', maxWidth: 400 }}>{children}</Box>
      </Box>
    </Box>
  );
}
