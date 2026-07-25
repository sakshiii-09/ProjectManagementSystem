/**
 * PTS - Dashboard Scripts (with live chart data)
 * File: assets/js/dashboard.js
 */

document.addEventListener('DOMContentLoaded', function () {

    /* ── Greeting ──────────────────────────────── */
    var greetEl = document.getElementById('dashGreeting');
    if (greetEl) {
        var h = new Date().getHours();
        greetEl.textContent = (h < 12 ? 'Good Morning' : h < 17 ? 'Good Afternoon' : 'Good Evening');
    }

    /* ── Animated stat counters ────────────────── */
    function animateCount(el, target) {
        if (isNaN(target) || target === 0) { el.textContent = target; return; }
        var start = 0, dur = 800, startTime = null;
        function step(ts) {
            if (!startTime) startTime = ts;
            var prog = Math.min((ts - startTime) / dur, 1);
            var ease = 1 - Math.pow(1 - prog, 3);
            el.textContent = Math.round(ease * target);
            if (prog < 1) requestAnimationFrame(step);
        }
        requestAnimationFrame(step);
    }

    /* ── Load live stats then draw charts ─────── */
    var ctx = window.location.pathname.split('/').slice(0,-1).join('/');
    fetch(ctx + '/Dashboard?action=stats')
        .then(function(r){ return r.json(); })
        .then(function(d){
            // Stat card numbers
            var emp  = document.getElementById('statEmployees');
            var proj = document.getElementById('statProjects');
            var task = document.getElementById('statTasks');
            var done = document.getElementById('statTasksDone');
            if (emp)  animateCount(emp,  d.employees || 0);
            if (proj) animateCount(proj, d.projects  || 0);
            if (task) animateCount(task, d.tasks     || 0);
            if (done) animateCount(done, d.tasksCompleted || 0);

            // Pie chart with live project stats
            var ps = d.projectStats || {};
            drawPieChart([
                { label:'Completed',   value: ps.completed  || 0, color:'#22c55e' },
                { label:'In Progress', value: ps.inProgress || 0, color:'#1a56db' },
                { label:'On Hold',     value: ps.onHold     || 0, color:'#f59e0b' },
                { label:'Not Started', value: ps.notStarted || 0, color:'#ef4444' }
            ]);

            // Update pie legend counts
            updateLegend(ps, d.projects || 0);

            // Bar chart with live task stats
            var ts = d.taskStats || {};
            drawBarChart(ts, d.tasks || 0);

            // My Tasks table
            var myTasksBody = document.getElementById('myTasksBody');
            if (myTasksBody) {
                if (d.myTasks && d.myTasks.length) {
                    var priorityMap = {
                        'High':'badge-high', 'Medium':'badge-medium', 'Low':'badge-low'
                    };
                    var statusMap = {
                        'In Progress':'badge-inprogress', 'On Hold':'badge-onhold',
                        'Completed':'badge-completed', 'Not Started':'badge-notstarted',
                        'Overdue':'badge-overdue'
                    };
                    var html = '';
                    d.myTasks.forEach(function(t){
                        var fmtDate = t.dueDate ? (function(dt){
                            var m=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
                            var parts=dt.split('-');
                            return parts.length===3 ? parts[2]+' '+m[parseInt(parts[1],10)-1]+' '+parts[0] : dt;
                        })(t.dueDate) : '-';
                        
                        html += '<tr>' +
                            '<td><a href="tasks.jsp" style="color:#1a56db;font-weight:500;">' + escHtml(t.name||'') + '</a></td>' +
                            '<td><a href="projects.jsp" style="color:#374151;">' + escHtml(t.projectName||'') + '</a></td>' +
                            '<td>' + fmtDate + '</td>' +
                            '<td><span class="badge ' + (priorityMap[t.priority]||'badge-medium') + '">' + escHtml(t.priority||'') + '</span></td>' +
                            '<td><span class="badge ' + (statusMap[t.status]||'badge-pending') + '">' + escHtml(t.status||'') + '</span></td>' +
                        '</tr>';
                    });
                    myTasksBody.innerHTML = html;
                } else {
                    myTasksBody.innerHTML = '<tr><td colspan="5" style="text-align:center;color:#6b7280;padding:16px;">No pending tasks.</td></tr>';
                }
            }

            // Recent Activities
            var recentActBody = document.getElementById('recentActivityBody');
            if (recentActBody) {
                if (d.recentActivities && d.recentActivities.length) {
                    var html = '';
                    var iconMap = {
                        'Employee': '👤', 'Client': '💼', 'Project': '📁',
                        'Task': '✅', 'User': '🧑', 'Login': '🔑', 'System': '⚙️'
                    };
                    var colorMap = {
                        'Employee': 'blue', 'Client': 'green', 'Project': 'purple',
                        'Task': 'orange', 'User': 'red', 'Login': 'blue', 'System': 'red'
                    };
                    
                    d.recentActivities.forEach(function(l){
                        var icon = iconMap[l.module] || '💬';
                        var color = colorMap[l.module] || 'blue';
                        var timeStr = formatTimeAgo(l.createdAt);
                        
                        html += '<div class="activity-item">' +
                            '<div class="activity-icon-wrap ' + color + '">' + icon + '</div>' +
                            '<div class="activity-body">' +
                                '<div class="activity-title" style="color:#1e293b;font-weight:500;">' + escHtml(l.description||'') + '</div>' +
                                '<div class="activity-desc">By ' + escHtml(l.fullName||'') + ' (' + escHtml(l.username||'') + ')</div>' +
                                '<div class="activity-time">' + timeStr + '</div>' +
                            '</div>' +
                        '</div>';
                    });
                    recentActBody.innerHTML = html;
                } else {
                    recentActBody.innerHTML = '<div style="text-align:center;color:#6b7280;padding:16px;grid-column:1/-1;">No recent activity.</div>';
                }
            }

            // Recent Projects table
            var recentProjBody = document.getElementById('recentProjBody');
            if (recentProjBody) {
                if (d.recentProjects && d.recentProjects.length) {
                    var statusMap = {
                        'In Progress':'badge-inprogress', 'On Hold':'badge-onhold',
                        'Completed':'badge-completed', 'Not Started':'badge-notstarted'
                    };
                    var html = '';
                    d.recentProjects.forEach(function(p){
                        var fmtDate = p.endDate ? (function(dt){
                            var m=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
                            var parts=dt.split('-');
                            return parts.length===3 ? parts[2]+' '+m[parseInt(parts[1],10)-1]+' '+parts[0] : dt;
                        })(p.endDate) : '-';
                        
                        html += '<tr>' +
                            '<td><a href="projects.jsp" style="color:#1a56db;font-weight:500;">' + escHtml(p.name||'') + '</a></td>' +
                            '<td>' + escHtml(p.client||'') + '</td>' +
                            '<td>' + escHtml(p.manager||'') + '</td>' +
                            '<td><span class="badge ' + (statusMap[p.status]||'') + '">' + escHtml(p.status||'') + '</span></td>' +
                            '<td>' + fmtDate + '</td>' +
                        '</tr>';
                    });
                    recentProjBody.innerHTML = html;
                } else {
                    recentProjBody.innerHTML = '<tr><td colspan="5" style="text-align:center;color:#6b7280;padding:16px;">No recent projects.</td></tr>';
                }
            }
        })
        .catch(function(e){
            console.warn('Dashboard stats error:', e);
            // Fallback — draw with zeros
            drawPieChart([
                { label:'Completed', value:1, color:'#22c55e' },
                { label:'In Progress', value:1, color:'#1a56db' },
                { label:'On Hold', value:1, color:'#f59e0b' },
                { label:'Not Started', value:1, color:'#ef4444' }
            ]);
            var myTasksBody = document.getElementById('myTasksBody');
            if (myTasksBody) {
                myTasksBody.innerHTML = '<tr><td colspan="5" style="text-align:center;color:#ef4444;padding:16px;">Failed to load tasks.</td></tr>';
            }
            var recentActBody = document.getElementById('recentActivityBody');
            if (recentActBody) {
                recentActBody.innerHTML = '<div style="text-align:center;color:#ef4444;padding:16px;grid-column:1/-1;">Failed to load activities.</div>';
            }
            var recentProjBody = document.getElementById('recentProjBody');
            if (recentProjBody) {
                recentProjBody.innerHTML = '<tr><td colspan="5" style="text-align:center;color:#ef4444;padding:16px;">Failed to load projects.</td></tr>';
            }
        });

    /* ── Bar hover tooltip ─────────────────────── */
    document.querySelectorAll('.bar').forEach(function(bar) {
        bar.addEventListener('mouseenter', function(e){
            showTooltip(e, (bar.dataset.label||'')+': '+(bar.dataset.value||''));
        });
        bar.addEventListener('mousemove', moveTooltip);
        bar.addEventListener('mouseleave', hideTooltip);
    });
});

/* ══════════════════════════════════════════════════
   PIE CHART  (SVG donut, data-driven)
   ══════════════════════════════════════════════════ */
function drawPieChart(data) {
    var svg = document.getElementById('pieChartSvg');
    if (!svg) return;
    svg.innerHTML = '';

    var cx = 75, cy = 75, r = 65, innerR = 35;
    var total = data.reduce(function(s,d){ return s + d.value; }, 0);
    if (total === 0) {
        // Grey placeholder circle when no data
        var circle = document.createElementNS('http://www.w3.org/2000/svg','circle');
        circle.setAttribute('cx', cx); circle.setAttribute('cy', cy);
        circle.setAttribute('r', r); circle.setAttribute('fill', '#e5e7eb');
        svg.appendChild(circle);
        var inner = document.createElementNS('http://www.w3.org/2000/svg','circle');
        inner.setAttribute('cx', cx); inner.setAttribute('cy', cy);
        inner.setAttribute('r', innerR); inner.setAttribute('fill', '#fff');
        svg.appendChild(inner);
        return;
    }

    var startAngle = -90;
    data.forEach(function(slice) {
        if (slice.value === 0) return;
        var angle    = (slice.value / total) * 360;
        var endAngle = startAngle + angle;
        var large    = angle > 180 ? 1 : 0;

        function pt(ang, rad) {
            return { x: cx + rad * Math.cos(ang*Math.PI/180),
                     y: cy + rad * Math.sin(ang*Math.PI/180) };
        }
        var o1=pt(startAngle,r), o2=pt(endAngle,r);
        var i1=pt(startAngle,innerR), i2=pt(endAngle,innerR);

        var path = document.createElementNS('http://www.w3.org/2000/svg','path');
        path.setAttribute('d',
            'M '+i1.x+' '+i1.y+' L '+o1.x+' '+o1.y+
            ' A '+r+' '+r+' 0 '+large+' 1 '+o2.x+' '+o2.y+
            ' L '+i2.x+' '+i2.y+
            ' A '+innerR+' '+innerR+' 0 '+large+' 0 '+i1.x+' '+i1.y+' Z');
        path.setAttribute('fill', slice.color);
        path.setAttribute('stroke','#fff');
        path.setAttribute('stroke-width','2');
        path.style.cursor = 'pointer';

        var pct = Math.round((slice.value/total)*100);
        path.addEventListener('mouseenter', function(e){
            path.setAttribute('opacity','0.82');
            showTooltip(e, slice.label+': '+slice.value+' ('+pct+'%)');
        });
        path.addEventListener('mousemove', moveTooltip);
        path.addEventListener('mouseleave', function(){ path.setAttribute('opacity','1'); hideTooltip(); });

        svg.appendChild(path);
        startAngle = endAngle;
    });
}

function updateLegend(ps, total) {
    var rows = document.querySelectorAll('.legend-count');
    var labels = ['Completed','In Progress','On Hold','Not Started'];
    var vals   = [ps.completed||0, ps.inProgress||0, ps.onHold||0, ps.notStarted||0];
    rows.forEach(function(el, i){
        var pct = total > 0 ? Math.round((vals[i]/total)*100) : 0;
        el.textContent = vals[i] + ' (' + pct + '%)';
    });
}

/* ══════════════════════════════════════════════════
   BAR CHART  (live task stats)
   ══════════════════════════════════════════════════ */
function drawBarChart(ts, total) {
    var maxH = 120;
    var groups = [
        { label:'Not Started', total: ts.notStarted||0, completed: 0,                    pending: ts.notStarted||0  },
        { label:'In Progress', total: ts.inProgress||0, completed: 0,                    pending: ts.inProgress||0  },
        { label:'Overdue',     total: ts.overdue||0,    completed: 0,                    pending: ts.overdue||0     },
        { label:'Completed',   total: ts.completed||0,  completed: ts.completed||0,      pending: 0                 }
    ];
    var max = Math.max.apply(null, groups.map(function(g){ return g.total; })) || 1;

    var area = document.querySelector('.bar-chart-area');
    if (!area) return;
    area.innerHTML = '';

    groups.forEach(function(g){
        var totalH     = Math.round((g.total    / max) * maxH);
        var completedH = Math.round((g.completed/ max) * maxH);
        var pendingH   = Math.round((g.pending  / max) * maxH);

        var group = document.createElement('div');
        group.className = 'bar-group';
        group.innerHTML =
            '<div class="bar-group-bars">' +
                '<div class="bar total"     style="height:'+totalH+'px;"     data-label="Total"     data-value="'+g.total+'">'+
                    '<span class="bar-label">'+g.total+'</span></div>' +
                '<div class="bar completed" style="height:'+completedH+'px;" data-label="Completed" data-value="'+g.completed+'">'+
                    '<span class="bar-label">'+g.completed+'</span></div>' +
                '<div class="bar pending"   style="height:'+pendingH+'px;"   data-label="Pending"   data-value="'+g.pending+'">'+
                    '<span class="bar-label">'+g.pending+'</span></div>' +
            '</div>' +
            '<div class="bar-group-label">'+g.label+'</div>';

        group.querySelectorAll('.bar').forEach(function(bar){
            bar.addEventListener('mouseenter', function(e){
                showTooltip(e, (bar.dataset.label)+': '+(bar.dataset.value));
            });
            bar.addEventListener('mousemove', moveTooltip);
            bar.addEventListener('mouseleave', hideTooltip);
        });
        area.appendChild(group);
    });
}

/* ══════════════════════════════════════════════════
   TOOLTIP
   ══════════════════════════════════════════════════ */
var _tooltip = null;
function getTooltip() {
    if (!_tooltip) {
        _tooltip = document.createElement('div');
        _tooltip.style.cssText =
            'position:fixed;background:#1e293b;color:#fff;padding:5px 10px;' +
            'border-radius:6px;font-size:12px;pointer-events:none;z-index:9999;' +
            'white-space:nowrap;display:none;box-shadow:0 2px 8px rgba(0,0,0,0.2);';
        document.body.appendChild(_tooltip);
    }
    return _tooltip;
}
function showTooltip(e,text){ var t=getTooltip(); t.textContent=text; t.style.display='block'; moveTooltip(e); }
function moveTooltip(e){ var t=getTooltip(); t.style.left=(e.clientX+12)+'px'; t.style.top=(e.clientY-28)+'px'; }
function hideTooltip(){ getTooltip().style.display='none'; }

/* ══════════════════════════════════════════════════
   HELPERS & SECURITY
   ══════════════════════════════════════════════════ */
function escHtml(str) {
    if (!str) return '';
    return str.replace(/&/g, '&amp;')
              .replace(/</g, '&lt;')
              .replace(/>/g, '&gt;')
              .replace(/"/g, '&quot;')
              .replace(/'/g, '&#039;');
}

function formatTimeAgo(dateStr) {
    if (!dateStr) return '';
    var cleanStr = dateStr.split('.')[0].replace(' ', 'T');
    var date = new Date(cleanStr);
    if (isNaN(date.getTime())) {
        return dateStr;
    }
    var diffMs = new Date() - date;
    var diffSec = Math.round(diffMs / 1000);
    var diffMin = Math.round(diffSec / 60);
    var diffHr = Math.round(diffMin / 60);
    var diffDays = Math.round(diffHr / 24);

    if (diffSec < 60) {
        return 'Just now';
    } else if (diffMin < 60) {
        return diffMin + ' minute' + (diffMin > 1 ? 's' : '') + ' ago';
    } else if (diffHr < 24) {
        return diffHr + ' hour' + (diffHr > 1 ? 's' : '') + ' ago';
    } else if (diffDays < 7) {
        return diffDays + ' day' + (diffDays > 1 ? 's' : '') + ' ago';
    } else {
        var parts = dateStr.split(' ')[0].split('-');
        if (parts.length === 3) {
            var m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
            return parts[2] + ' ' + m[parseInt(parts[1], 10) - 1] + ' ' + parts[0];
        }
        return dateStr;
    }
}
