{# ========================================================================= #}
{# ET Collapsible Offcanvas Admin Drawer                                    #}
{# Rendered ONLY when an admin is in Admin Mode. Learner mode is 100% clean. #}
{# ========================================================================= #}
{% if _u.is_admin == 1 and et_view_mode == 'admin' %}
<div id="et-admin-drawer" class="et-admin-drawer">
    <div class="et-admin-drawer-header">
        <div style="display: flex; align-items: center; gap: 8px;">
            <span class="gf-brand-dot"></span>
            <span class="et-drawer-title">Sparky Admin</span>
        </div>
        <button type="button" class="et-drawer-close" onclick="closeEtAdminDrawer()" title="Close Drawer">&times;</button>
    </div>

    <!-- Quick Relocated Admin Course Manager CTA -->
    <div style="margin-bottom: 16px;">
        <a href="{{ _p.web_main }}admin/course_list.php" class="btn btn-sm btn-block" style="background: #4F46E5; color: #FFFFFF; font-weight: 700; border-radius: 8px; padding: 9px 14px; text-decoration: none; display: flex; align-items: center; justify-content: center; gap: 8px; box-shadow: 0 2px 10px rgba(79, 70, 229, 0.4);">
            <em class="fa fa-sliders"></em> Admin Course Manager
        </a>
    </div>

    <nav class="gf-sidebar-nav">
        <!-- Admin Group 1: Users & Learners -->
        <div class="gf-nav-group active-group" id="homeGroupUsers">
            <div class="gf-nav-group-header" onclick="toggleGfNav('homeGroupUsers')">
                <div class="gf-header-left">
                    <i class="fa fa-users"></i>
                    <span>Users & Learners</span>
                </div>
                <i class="fa fa-chevron-down gf-group-chevron"></i>
            </div>
            <ul class="gf-nav-tree-list">
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/user_dashboard.php?role=student" class="gf-nav-tree-link">
                        Students
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/user_dashboard.php?role=teacher" class="gf-nav-tree-link">
                        Teachers & Instructors
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/user_dashboard.php?role=admin" class="gf-nav-tree-link">
                        Admin Accounts
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/user_add.php" class="gf-nav-tree-link gf-add-link">
                        + Add User
                    </a>
                </li>
            </ul>
        </div>

        <!-- Admin Group 2: Courses & Content -->
        <div class="gf-nav-group active-group" id="homeGroupCourses">
            <div class="gf-nav-group-header" onclick="toggleGfNav('homeGroupCourses')">
                <div class="gf-header-left">
                    <i class="fa fa-laptop"></i>
                    <span>Courses & Content</span>
                </div>
                <i class="fa fa-chevron-down gf-group-chevron"></i>
            </div>
            <ul class="gf-nav-tree-list">
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/course_list.php" class="gf-nav-tree-link">
                        All Courses
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/course_category.php" class="gf-nav-tree-link">
                        Categories
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/awarded_certificates.php" class="gf-nav-tree-link">
                        Awarded Certificates
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/certificate_blueprints.php" class="gf-nav-tree-link">
                        Certificate Blueprints
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/questions.php" class="gf-nav-tree-link">
                        Question Bank
                    </a>
                </li>
            </ul>
        </div>

        <!-- Admin Group 3: Coaching & Cohorts -->
        <div class="gf-nav-group active-group" id="homeGroupCoaching">
            <div class="gf-nav-group-header" onclick="toggleGfNav('homeGroupCoaching')">
                <div class="gf-header-left">
                    <i class="fa fa-calendar-check-o"></i>
                    <span>Coaching & Cohorts</span>
                </div>
                <i class="fa fa-chevron-down gf-group-chevron"></i>
            </div>
            <ul class="gf-nav-tree-list">
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}session/session_list.php" class="gf-nav-tree-link">
                        All Coaching Programs
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}session/session_category_list.php" class="gf-nav-tree-link">
                        Cohorts & Sessions
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}session/session_add.php" class="gf-nav-tree-link gf-add-link">
                        + Create Program
                    </a>
                </li>
            </ul>
        </div>

        <!-- Admin Group 4: System Administration -->
        <div class="gf-nav-group active-group" id="homeGroupSystem">
            <div class="gf-nav-group-header" onclick="toggleGfNav('homeGroupSystem')">
                <div class="gf-header-left">
                    <i class="fa fa-cog"></i>
                    <span>System Settings</span>
                </div>
                <i class="fa fa-chevron-down gf-group-chevron"></i>
            </div>
            <ul class="gf-nav-tree-list">
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/index.php" class="gf-nav-tree-link">
                        Platform Overview
                    </a>
                </li>
                <li class="gf-nav-tree-item">
                    <a href="{{ _p.web_main }}admin/settings.php" class="gf-nav-tree-link">
                        Platform Settings
                    </a>
                </li>
            </ul>
        </div>

        <!-- Quick Switcher to Learner View -->
        <div style="margin-top: 18px; padding-top: 14px; border-top: 1px solid rgba(79, 70, 229, 0.25);">
            <a href="{{ _p.web }}user_portal.php?action=set_view_mode&mode=learner" class="btn btn-sm btn-block" style="background: rgba(255, 255, 255, 0.08); color: #CBD5E1; border: 1px solid rgba(255, 255, 255, 0.15); font-weight: 600; border-radius: 6px; padding: 7px 12px; text-decoration: none; display: flex; align-items: center; justify-content: center; gap: 8px;">
                <i class="fa fa-graduation-cap"></i> Switch to Learner View
            </a>
        </div>
    </nav>
</div>
<div id="et-admin-drawer-backdrop" class="et-admin-drawer-backdrop" onclick="closeEtAdminDrawer()"></div>

<style>
.et-admin-drawer {
    position: fixed !important;
    top: 0 !important;
    left: 0 !important;
    width: 310px !important;
    height: 100vh !important;
    background: #0B1120 !important;
    color: #E2E8F0 !important;
    z-index: 100000 !important;
    overflow-y: auto !important;
    padding: 24px 20px !important;
    box-shadow: 12px 0 35px rgba(0, 0, 0, 0.5) !important;
    transform: translateX(-100%) !important;
    transition: transform 0.3s cubic-bezier(0.16, 1, 0.3, 1) !important;
}
.et-admin-drawer.open {
    transform: translateX(0) !important;
}
.et-admin-drawer-backdrop {
    position: fixed !important;
    top: 0 !important;
    left: 0 !important;
    width: 100vw !important;
    height: 100vh !important;
    background: rgba(15, 23, 42, 0.6) !important;
    backdrop-filter: blur(4px) !important;
    z-index: 99999 !important;
    opacity: 0 !important;
    pointer-events: none !important;
    transition: opacity 0.3s ease !important;
}
.et-admin-drawer-backdrop.open {
    opacity: 1 !important;
    pointer-events: auto !important;
}
.et-admin-drawer-header {
    display: flex !important;
    justify-content: space-between !important;
    align-items: center !important;
    margin-bottom: 20px !important;
    padding-bottom: 16px !important;
    border-bottom: 1px solid rgba(255, 255, 255, 0.08) !important;
}
.et-drawer-title {
    font-size: 12px !important;
    font-weight: 800 !important;
    letter-spacing: 1.5px !important;
    text-transform: uppercase !important;
    color: #FFFFFF !important;
}
.et-drawer-close {
    background: none !important;
    border: none !important;
    color: #94A3B8 !important;
    font-size: 26px !important;
    line-height: 1 !important;
    cursor: pointer !important;
    padding: 0 !important;
    margin: 0 !important;
    transition: color 0.2s !important;
}
.et-drawer-close:hover {
    color: #FFFFFF !important;
}
.gf-brand-dot {
    width: 8px !important;
    height: 8px !important;
    border-radius: 50% !important;
    background: #3B82F6 !important;
    box-shadow: 0 0 10px #3B82F6, 0 0 4px #60A5FA !important;
    display: inline-block !important;
}
.gf-sidebar-nav {
    display: flex !important;
    flex-direction: column !important;
    gap: 6px !important;
}
.gf-nav-group-header {
    display: flex !important;
    justify-content: space-between !important;
    align-items: center !important;
    padding: 12px 14px !important;
    border-radius: 8px !important;
    cursor: pointer !important;
    color: #94A3B8 !important;
    font-weight: 600 !important;
    font-size: 13.5px !important;
    transition: all 0.2s !important;
    user-select: none !important;
}
.gf-nav-group-header:hover {
    background: rgba(255, 255, 255, 0.05) !important;
    color: #FFFFFF !important;
}
.gf-header-left {
    display: flex !important;
    align-items: center !important;
    gap: 10px !important;
}
.gf-header-left i {
    font-size: 15px !important;
    color: #818CF8 !important;
}
.gf-group-chevron {
    font-size: 11px !important;
    color: #64748B !important;
    transition: transform 0.2s !important;
}
.gf-nav-group.collapsed .gf-group-chevron {
    transform: rotate(-90deg) !important;
}
.gf-nav-group.collapsed .gf-nav-tree-list {
    display: none !important;
}
.gf-nav-tree-list {
    list-style: none !important;
    margin: 4px 0 12px 0 !important;
    padding: 0 0 0 18px !important;
    border-left: 1px solid rgba(255, 255, 255, 0.1) !important;
    margin-left: 20px !important;
}
.gf-nav-tree-item {
    position: relative !important;
    margin: 5px 0 !important;
}
.gf-nav-tree-item::before {
    content: "" !important;
    position: absolute !important;
    left: -18px !important;
    top: 50% !important;
    width: 12px !important;
    height: 1px !important;
    background: rgba(255, 255, 255, 0.1) !important;
}
.gf-nav-tree-link {
    color: #94A3B8 !important;
    text-decoration: none !important;
    font-size: 13px !important;
    font-weight: 500 !important;
    display: block !important;
    padding: 4px 8px !important;
    border-radius: 6px !important;
    transition: all 0.15s !important;
}
.gf-nav-tree-link:hover {
    color: #FFFFFF !important;
    background: rgba(255, 255, 255, 0.06) !important;
}
.gf-add-link {
    color: #818CF8 !important;
    font-weight: 600 !important;
}
.gf-add-link:hover {
    color: #A5B4FC !important;
}
</style>

<script>
function openEtAdminDrawer() {
    var drawer = document.getElementById('et-admin-drawer');
    var backdrop = document.getElementById('et-admin-drawer-backdrop');
    if (drawer) drawer.classList.add('open');
    if (backdrop) backdrop.classList.add('open');
    document.body.style.overflow = 'hidden';
}

function closeEtAdminDrawer() {
    var drawer = document.getElementById('et-admin-drawer');
    var backdrop = document.getElementById('et-admin-drawer-backdrop');
    if (drawer) drawer.classList.remove('open');
    if (backdrop) backdrop.classList.remove('open');
    document.body.style.overflow = '';
}

function toggleEtAdminDrawer() {
    var drawer = document.getElementById('et-admin-drawer');
    if (drawer && drawer.classList.contains('open')) {
        closeEtAdminDrawer();
    } else {
        openEtAdminDrawer();
    }
}

function toggleGfNav(groupId) {
    var group = document.getElementById(groupId);
    if (group) {
        group.classList.toggle('collapsed');
    }
}

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        closeEtAdminDrawer();
    }
});
</script>
{% endif %}