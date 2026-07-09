import { useState } from 'react';
import { Box, Toolbar } from '@mui/material';
import { Outlet, useLocation } from 'react-router-dom';
import Sidebar, { SIDEBAR_WIDTH } from '../components/layout/Sidebar';
import Topbar from '../components/layout/Topbar';
import Breadcrumbs from '../components/layout/Breadcrumbs';
import { getNavItemByPath } from '../constants/navigation';
import { ROUTES } from '../constants/routes';

/**
 * Shared shell for every authenticated screen. Individual pages only
 * render their own content via <Outlet />; the sidebar, topbar,
 * breadcrumb and responsive drawer behavior live here once.
 */
export default function DashboardLayout() {
  const [mobileOpen, setMobileOpen] = useState(false);
  const location = useLocation();

  const currentNavItem = getNavItemByPath(location.pathname);
  const pageTitle = currentNavItem?.label || 'Parking Admin';
  const breadcrumbItems =
    location.pathname === ROUTES.DASHBOARD
      ? [{ label: 'Dashboard' }]
      : [{ label: 'Dashboard', path: ROUTES.DASHBOARD }, { label: pageTitle }];

  return (
    <Box sx={{ display: 'flex', minHeight: '100vh', bgcolor: 'background.default' }}>
      <Topbar onMenuClick={() => setMobileOpen(true)} title={pageTitle} />
      <Sidebar mobileOpen={mobileOpen} onClose={() => setMobileOpen(false)} />

      <Box
        component="main"
        sx={{
          flexGrow: 1,
          width: { md: `calc(100% - ${SIDEBAR_WIDTH}px)` },
          minWidth: 0,
        }}
      >
        <Toolbar />
        <Box sx={{ p: { xs: 2, sm: 3, md: 4 } }}>
          <Breadcrumbs items={breadcrumbItems} />
          <Outlet />
        </Box>
      </Box>
    </Box>
  );
}
