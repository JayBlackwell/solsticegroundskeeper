# frozen_string_literal: true

module NavigationHelper
  def navigation_items
    {
      'workboard' => {
        path: workboard_jobs_path,
        icon: 'bi-clipboard-check',
        label: 'Workboard',
        active: current_page?(workboard_jobs_path)
      },
      'tasks' => {
        path: tasks_path,
        icon: 'bi-list-task',
        label: 'Tasks',
        active: current_page?(tasks_path) || current_page?(new_task_path) || controller_name == 'tasks'
      },
      'employees' => {
        path: employees_path,
        icon: 'bi-people',
        label: 'Employees',
        active: current_page?(employees_path)
      },
      'equipment' => {
        path: equipment_index_path,
        icon: 'bi-tools',
        label: 'Equipment',
        active: current_page?(equipment_index_path)
      },
      'safety' => {
        path: safety_cards_path,
        icon: 'bi-shield-check',
        label: 'Safety',
        active: current_page?(safety_cards_path)
      },
      'reports' => {
        path: reports_path,
        icon: 'bi-bar-chart',
        label: 'Reports',
        active: current_page?(reports_path)
      },
      'measurements' => {
        path: dashboard_growing_degree_days_path,
        icon: 'bi-thermometer-half',
        label: 'Measurements',
        active: current_page?(dashboard_growing_degree_days_path) || current_page?(growing_degree_days_path) || current_page?(weather_data_path)
      },
      'turf_management' => {
        path: turf_management_root_path,
        icon: 'bi-rulers',
        label: 'Turf Management',
        active: controller.controller_path.start_with?('turf_management')
      },
      'time_clock' => {
        path: time_clock_index_path,
        icon: 'bi-clock',
        label: 'Time Clock',
        active: controller_name == 'time_clock'
      },
      'display_board' => {
        path: display_board_root_path,
        icon: 'bi-tv',
        label: 'Display Board',
        target: '_blank',
        active: false
      }
    }
  end

  def sorted_navigation_items
    nav_items = navigation_items
    order = current_user.nav_order

    # Build ordered list with nav_key
    result = []

    # Add items in user's preferred order
    order.each do |key|
      if nav_items.key?(key)
        result << nav_items[key].merge(nav_key: key)
      end
    end

    # Add any new items that aren't in the saved order (for newly added features)
    nav_items.each do |key, item|
      unless order.include?(key)
        result << item.merge(nav_key: key)
      end
    end

    result
  end
end
