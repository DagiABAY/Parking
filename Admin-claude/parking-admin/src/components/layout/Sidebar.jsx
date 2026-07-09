import { Box, Drawer, List, ListItemButton, ListItemIcon, ListItemText, Toolbar, Typography, Divider } from '@mui/material';
import { NavLink, useLocation } from 'react-router-dom';
import LocalParkingRoundedIcon from '@mui/icons-material/LocalParkingRounded';
import LogoutRoundedIcon from '@mui/icons-material/LogoutRounded';
import { NAV_ITEMS } from '../../constants/navigation';
import { useAuth } from '../../context/AuthContext';

export const SIDEBAR_WIDTH = 264;

function SidebarContent({ onNavigate }) {
  const location = useLocation();
  const { logout } = useAuth();

  return (
    <Box sx={{ display: 'flex', flexDirection: 'column', height: '100%', bgcolor: 'navy.main', color: '#fff' }}>
      <Toolbar sx={{ px: 3, gap: 1.25 }}>
        <LocalParkingRoundedIcon sx={{ color: 'secondary.main' }} />
        <Typography variant="h6" sx={{ fontSize: '1.05rem', letterSpacing: '-0.01em' }}>
          Parking Admin
        </Typography>
      </Toolbar>

      <Divider sx={{ borderColor: 'rgba(255,255,255,0.08)' }} />

      <List sx={{ flexGrow: 1, px: 1.5, py: 2 }}>
        {NAV_ITEMS.map(({ label, icon: Icon, path }) => {
          const selected = location.pathname === path;
          return (
            <ListItemButton
              key={path}
              component={NavLink}
              to={path}
              onClick={onNavigate}
              selected={selected}
              sx={{
                borderRadius: 2,
                mb: 0.5,
                color: 'rgba(255,255,255,0.75)',
                '&.Mui-selected': {
                  bgcolor: 'rgba(79, 124, 209, 0.18)',
                  color: '#fff',
                  '& .MuiListItemIcon-root': { color: 'secondary.main' },
                },
                '&:hover': { bgcolor: 'rgba(255,255,255,0.06)' },
              }}
            >
              <ListItemIcon sx={{ minWidth: 36, color: 'inherit' }}>
                <Icon fontSize="small" />
              </ListItemIcon>
              <ListItemText primary={label} primaryTypographyProps={{ fontWeight: 500, fontSize: '0.9rem' }} />
            </ListItemButton>
          );
        })}
      </List>

      <Divider sx={{ borderColor: 'rgba(255,255,255,0.08)' }} />

      <List sx={{ px: 1.5, py: 1.5 }}>
        <ListItemButton
          onClick={logout}
          sx={{
            borderRadius: 2,
            color: 'rgba(255,255,255,0.75)',
            '&:hover': { bgcolor: 'rgba(255,255,255,0.06)' },
          }}
        >
          <ListItemIcon sx={{ minWidth: 36, color: 'inherit' }}>
            <LogoutRoundedIcon fontSize="small" />
          </ListItemIcon>
          <ListItemText primary="Logout" primaryTypographyProps={{ fontWeight: 500, fontSize: '0.9rem' }} />
        </ListItemButton>
      </List>
    </Box>
  );
}

export default function Sidebar({ mobileOpen, onClose }) {
  return (
    <Box component="nav" sx={{ width: { md: SIDEBAR_WIDTH }, flexShrink: { md: 0 } }}>
      {/* Temporary drawer: mobile / tablet */}
      <Drawer
        variant="temporary"
        open={mobileOpen}
        onClose={onClose}
        ModalProps={{ keepMounted: true }}
        sx={{
          display: { xs: 'block', md: 'none' },
          '& .MuiDrawer-paper': { width: SIDEBAR_WIDTH, border: 'none' },
        }}
      >
        <SidebarContent onNavigate={onClose} />
      </Drawer>

      {/* Permanent drawer: desktop */}
      <Drawer
        variant="permanent"
        sx={{
          display: { xs: 'none', md: 'block' },
          '& .MuiDrawer-paper': { width: SIDEBAR_WIDTH, border: 'none' },
        }}
        open
      >
        <SidebarContent />
      </Drawer>
    </Box>
  );
}
