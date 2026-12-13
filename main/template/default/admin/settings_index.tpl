{# Modern Accessible Sparky Administration Hub #}
{% set blockMeta = {
    'block-admin-users': {
        'icon': 'fa-users',
        'tone': 'indigo',
        'desc': 'Manage learners, instructors, admin roles, CSV imports, and user groups.'
    },
    'block-admin-courses': {
        'icon': 'fa-book',
        'tone': 'blue',
        'desc': 'Create courses, organize categories, manage certificates, and question banks.'
    },
    'block-admin-platform': {
        'icon': 'fa-sliders',
        'tone': 'violet',
        'desc': 'Configure portal settings, languages, plugins, branding, and access rules.'
    },
    'block-admin-sessions': {
        'icon': 'fa-calendar-check-o',
        'tone': 'emerald',
        'desc': 'Organize coaching programs, cohorts, schedules, and session enrollments.'
    },
    'block-admin-settings': {
        'icon': 'fa-server',
        'tone': 'slate',
        'desc': 'Inspect system status, run maintenance tasks, and manage exports.'
    },
    'block-admin-skills': {
        'icon': 'fa-trophy',
        'tone': 'amber',
        'desc': 'Define skills, badges, competency levels, and learner skill profiles.'
    },
    'block-admin-gradebook': {
        'icon': 'fa-graduation-cap',
        'tone': 'rose',
        'desc': 'Configure certificate layouts, gradebooks, and scoring models.'
    },
    'block-admin-plugins': {
        'icon': 'fa-plug',
        'tone': 'cyan',
        'desc': 'Enable and configure installed LMS extensions and integrations.'
    },
    'block-admin-privacy': {
        'icon': 'fa-shield',
        'tone': 'teal',
        'desc': 'Manage personal data privacy requests and compliance settings.'
    }
} %}

<div class="et-admin-hub" id="etAdminHub">
    <!-- Top Header & Quick Actions -->
    <header class="et-admin-hub-hero" aria-labelledby="adminHubHeading">
        <div class="et-admin-hub-hero-main">
            <div class="et-admin-hub-badge">
                <em class="fa fa-shield" aria-hidden="true"></em>
                <span>Platform Administration</span>
            </div>
            <h1 id="adminHubHeading" class="et-admin-hub-title">Administration Control Center</h1>
            <p class="et-admin-hub-subtitle">
                Quickly find tools, manage users and courses, configure cohorts, and adjust platform settings.
            </p>
        </div>
        {% if _u.is_admin %}
            <div class="et-admin-hub-quick-actions" role="group" aria-label="Common administration shortcuts">
                <a href="user_add.php" class="btn-et-admin-shortcut primary">
                    <em class="fa fa-user-plus" aria-hidden="true"></em> Add User
                </a>
                <a href="course_add.php" class="btn-et-admin-shortcut secondary">
                    <em class="fa fa-plus-circle" aria-hidden="true"></em> Create Course
                </a>
                <a href="../session/session_add.php" class="btn-et-admin-shortcut secondary">
                    <em class="fa fa-calendar-plus-o" aria-hidden="true"></em> Create Cohort
                </a>
                <a href="settings.php" class="btn-et-admin-shortcut secondary">
                    <em class="fa fa-cog" aria-hidden="true"></em> Portal Settings
                </a>
            </div>
        {% endif %}
    </header>

    <!-- Instant Filter & Section Navigation Toolbar -->
    <div class="et-admin-hub-toolbar" role="search" aria-label="Filter administration tools">
        <div class="et-admin-filter-row">
            <div class="et-admin-filter-input-wrap">
                <em class="fa fa-search et-admin-filter-icon" aria-hidden="true"></em>
                <label for="etAdminToolFilter" class="sr-only">Filter administration tools by keyword</label>
                <input
                    type="search"
                    id="etAdminToolFilter"
                    class="et-admin-filter-input"
                    placeholder="Find any admin tool (e.g. certificates, import, languages, plugins, GDPR)... Press '/' to focus"
                    autocomplete="off"
                />
                <button
                    type="button"
                    id="etAdminToolFilterClear"
                    class="et-admin-filter-clear"
                    aria-label="Clear tool filter"
                    style="display: none;"
                >
                    <em class="fa fa-times" aria-hidden="true"></em>
                </button>
            </div>
            <div id="etAdminFilterStatus" class="et-admin-filter-status" aria-live="polite"></div>
        </div>

        <nav class="et-admin-section-pills" aria-label="Administration sections">
            <button type="button" class="et-admin-section-pill active" data-section="all" aria-pressed="true">
                All Sections
            </button>
            {% for block_key, block_item in blocks %}
                {% if block_item.items %}
                    <button
                        type="button"
                        class="et-admin-section-pill"
                        data-section="{{ block_item.class|default('block-' ~ loop.index) }}"
                        aria-pressed="false"
                    >
                        {% set meta = blockMeta[block_item.class]|default(null) %}
                        {% if meta %}
                            <em class="fa {{ meta.icon }}" aria-hidden="true"></em>
                        {% endif %}
                        {{ block_item.label }}
                    </button>
                {% endif %}
            {% endfor %}
        </nav>
    </div>

    <!-- Administration Section Cards Grid -->
    <section id="settings" class="et-admin-grid" aria-label="Administration tool categories">
        {% for block_key, block_item in blocks %}
            {% if block_item.items %}
                {% set blockClass = block_item.class|default('block-' ~ loop.index) %}
                {% set meta = blockMeta[blockClass]|default({'icon': 'fa-wrench', 'tone': 'indigo', 'desc': 'Platform configuration and management tools.'}) %}
                <article
                    id="tabs-{{ loop.index }}"
                    class="et-admin-card settings-block {{ blockClass }}"
                    data-section="{{ blockClass }}"
                    aria-labelledby="adminCardTitle-{{ loop.index }}"
                >
                    <div class="et-admin-card-header">
                        <div class="et-admin-card-title-wrap">
                            <span class="et-admin-card-icon tone-{{ meta.tone }}" aria-hidden="true">
                                <em class="fa {{ meta.icon }}"></em>
                            </span>
                            <div>
                                <h2 id="adminCardTitle-{{ loop.index }}" class="et-admin-card-title">
                                    {{ block_item.label }}
                                    {% if block_item.items is iterable %}
                                        <span class="et-admin-card-count" title="Number of tools">{{ block_item.items|length }}</span>
                                    {% endif %}
                                </h2>
                                <p class="et-admin-card-desc">{{ meta.desc }}</p>
                            </div>
                        </div>

                        {% if block_item.editable and _u.is_admin %}
                            <button
                                type="button"
                                class="et-admin-card-edit-btn admin-edit-block"
                                data-label="{{ block_item.label }}"
                                data-id="{{ block_item.class }}"
                                aria-label="Edit custom notes for {{ block_item.label }}"
                                title="Edit custom notes for {{ block_item.label }}"
                            >
                                <em class="fa fa-pencil" aria-hidden="true"></em>
                            </button>
                        {% endif %}
                    </div>

                    <div class="et-admin-card-body">
                        {% if block_item.search_form %}
                            <div class="et-admin-card-search">
                                {{ block_item.search_form }}
                            </div>
                        {% endif %}

                        {% if block_item.items is iterable %}
                            <div class="block-items-admin">
                                <ul class="et-admin-links-grid list-items-admin">
                                    {% for url in block_item.items %}
                                        <li class="et-admin-link-item{% if url.class %} {{ url.class }}{% endif %}" data-label="{{ url.label|lower }}">
                                            <a href="{{ url.url }}" class="et-admin-link-btn">
                                                <span class="et-admin-link-text">{{ url.label }}</span>
                                                <em class="fa fa-angle-right et-admin-link-arrow" aria-hidden="true"></em>
                                            </a>
                                        </li>
                                    {% endfor %}
                                </ul>
                            </div>
                        {% elseif block_item.items is not null %}
                            <div class="block-items-admin">
                                {{ block_item.items }}
                            </div>
                        {% endif %}

                        {% if block_item.extra is not null %}
                            <div class="et-admin-card-extra">
                                {{ block_item.extra }}
                            </div>
                        {% endif %}

                        {% if block_item.extraContent %}
                            <div class="et-admin-card-extra-content">
                                {{ block_item.extraContent }}
                            </div>
                        {% endif %}
                    </div>
                </article>
            {% endif %}
        {% endfor %}
    </section>

    <div id="etAdminEmptyState" class="et-admin-empty-state" style="display: none;" role="status">
        <em class="fa fa-search" aria-hidden="true"></em>
        <h3>No matching administration tools found</h3>
        <p>Try a different keyword or reset the section filter to view all tools.</p>
        <button type="button" id="etAdminResetAll" class="btn-et-primary">Reset Filters</button>
    </div>
</div>

{% if _u.is_admin %}
    <div class="modal fade" id="modal-extra" tabindex="-1" role="dialog" aria-labelledby="modal-extra-title">
        <div class="modal-dialog" role="document">
            <div class="modal-content" style="border-radius: 12px; overflow: hidden; border: 1px solid #E2E8F0;">
                <div class="modal-header" style="background: #0F172A; color: #FFFFFF;">
                    <button type="button" class="close" data-dismiss="modal" aria-label="{{ 'Close'|get_lang }}" style="color: #FFFFFF; opacity: 0.85;">
                        <span aria-hidden="true">&times;</span>
                    </button>
                    <h4 class="modal-title" id="modal-extra-title" style="font-weight: 700;">{{ 'Blocks'|get_lang }}</h4>
                </div>
                <div class="modal-body" style="padding: 20px;">
                    {{ extraDataForm }}
                </div>
            </div>
        </div>
    </div>
{% endif %}

<script>
    $(document).ready(function () {
        setTimeout(function(){
            $.ajax({
                url: '{{ web_admin_ajax_url }}?a=version',
                success: function (version) {
                    $(".admin-block-version").html(version);
                }
            });
        }, 3000);

        {% if _u.is_admin %}
            if (window.CKEDITOR && document.getElementById('extra_content')) {
                (function (CKEDITOR) {
                    CKEDITOR.replace('extra_content');
                    var extraContentEditor = CKEDITOR.instances.extra_content;

                    $('button.admin-edit-block').on('click', function (e) {
                        e.preventDefault();
                        var $self = $(this);

                        var extraContent = $.ajax('{{ _p.web_ajax }}admin.ajax.php', {
                            type: 'post',
                            data: {
                                a: 'get_extra_content',
                                block: $self.data('id')
                            }
                        });

                        $.when(extraContent).done(function (content) {
                            if (extraContentEditor) {
                                extraContentEditor.setData(content);
                            }
                            $('#extra-block').val($self.data('id'));
                            $('#modal-extra-title').text($self.data('label'));
                            $('#modal-extra').modal('show');
                        });
                    });
                })(window.CKEDITOR);
            }
        {% endif %}

        // Enhance search inputs injected by PHP inside each admin block with accessible placeholders
        $('.et-admin-card-search input[name="keyword"]').each(function () {
            var $card = $(this).closest('.et-admin-card');
            var sectionName = $.trim($card.find('.et-admin-card-title').clone().children().remove().end().text());
            if (!$(this).attr('placeholder')) {
                $(this).attr('placeholder', 'Quick search in ' + sectionName + '...');
            }
        });

        // Instant accessible tool filter + section tabs
        var activeSection = 'all';
        var $filterInput = $('#etAdminToolFilter');
        var $clearBtn = $('#etAdminToolFilterClear');
        var $statusEl = $('#etAdminFilterStatus');
        var $emptyEl = $('#etAdminEmptyState');

        function applyAdminHubFilters() {
            var q = $.trim($filterInput.val()).toLowerCase();
            $clearBtn.toggle(q.length > 0);

            var visibleCards = 0;
            var visibleTools = 0;

            $('.et-admin-card').each(function () {
                var $card = $(this);
                var sec = $card.data('section');
                var sectionMatches = (activeSection === 'all' || sec === activeSection);

                if (!sectionMatches) {
                    $card.hide();
                    return;
                }

                var $items = $card.find('.et-admin-link-item');
                if (q === '') {
                    $items.show();
                    $card.show();
                    visibleCards++;
                    visibleTools += $items.length;
                } else {
                    var cardTitle = $card.find('.et-admin-card-title').text().toLowerCase();
                    var cardMatches = cardTitle.indexOf(q) !== -1;
                    var matchedItems = 0;

                    $items.each(function () {
                        var $li = $(this);
                        var txt = ($li.data('label') || $li.text()).toString().toLowerCase();
                        if (cardMatches || txt.indexOf(q) !== -1) {
                            $li.show();
                            matchedItems++;
                        } else {
                            $li.hide();
                        }
                    });

                    if (matchedItems > 0) {
                        $card.show();
                        visibleCards++;
                        visibleTools += matchedItems;
                    } else {
                        $card.hide();
                    }
                }
            });

            if (q !== '' || activeSection !== 'all') {
                $statusEl.text('Showing ' + visibleTools + ' tool' + (visibleTools === 1 ? '' : 's') + ' across ' + visibleCards + ' section' + (visibleCards === 1 ? '' : 's'));
            } else {
                $statusEl.text('');
            }

            $emptyEl.toggle(visibleCards === 0);
        }

        $filterInput.on('input', applyAdminHubFilters);

        $clearBtn.on('click', function () {
            $filterInput.val('').trigger('focus');
            applyAdminHubFilters();
        });

        $('.et-admin-section-pill').on('click', function () {
            $('.et-admin-section-pill').removeClass('active').attr('aria-pressed', 'false');
            $(this).addClass('active').attr('aria-pressed', 'true');
            activeSection = $(this).data('section');
            applyAdminHubFilters();
        });

        $('#etAdminResetAll').on('click', function () {
            $filterInput.val('');
            activeSection = 'all';
            $('.et-admin-section-pill').removeClass('active').attr('aria-pressed', 'false');
            $('.et-admin-section-pill[data-section="all"]').addClass('active').attr('aria-pressed', 'true');
            applyAdminHubFilters();
        });

        $(document).on('keydown', function (e) {
            var tag = (e.target.tagName || '').toLowerCase();
            if (e.key === '/' && tag !== 'input' && tag !== 'textarea' && tag !== 'select') {
                e.preventDefault();
                $filterInput.focus();
            } else if (e.key === 'Escape' && document.activeElement === $filterInput[0] && $filterInput.val() !== '') {
                $filterInput.val('');
                applyAdminHubFilters();
            }
        });
    });
</script>
