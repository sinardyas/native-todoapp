import Cocoa

// MARK: - Todo Item Model
struct TodoItem {
    let id = UUID()
    var title: String
    var isCompleted: Bool = false
}

// MARK: - Main Application Delegate
class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var todoViewController: TodoViewController!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupWindow()
        setupViewController()
    }
    
    private func setupWindow() {
        window = NSWindow(
            contentRect: NSRect(x: 100, y: 100, width: 600, height: 800),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        
        window.title = "Native To Do App"
        window.center()
        window.makeKeyAndOrderFront(nil)
    }
    
    private func setupViewController() {
        todoViewController = TodoViewController()
        window.contentViewController = todoViewController
    }
    
    func applicationShouldTerminateWhenLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

// MARK: - Todo View Controller
class TodoViewController: NSViewController {
    private var todos: [TodoItem] = []
    
    // UI Elements
    private var scrollView: NSScrollView!
    private var tableView: NSTableView!
    private var addButton: NSButton!
    private var textField: NSTextField!
    
    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 400, height: 500))
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
    }
    
    private func setupUI() {
        // Input text field
        textField = NSTextField()
        textField.placeholderString = "Enter a new task..."
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.target = self
        textField.action = #selector(addTodo)
        
        // Add button
        addButton = NSButton()
        addButton.title = "Add Task"
        addButton.bezelStyle = .rounded
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.target = self
        addButton.action = #selector(addTodo)
        
        // Table view setup
        tableView = NSTableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.headerView = nil
        
        // Create table column
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("TodoColumn"))
        column.title = "Tasks"
        column.width = 350
        tableView.addTableColumn(column)
        
        // Scroll view
        scrollView = NSScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.documentView = tableView
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .bezelBorder
        
        // Add subviews
        view.addSubview(textField)
        view.addSubview(addButton)
        view.addSubview(scrollView)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Text field constraints
            textField.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            textField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            textField.trailingAnchor.constraint(equalTo: addButton.leadingAnchor, constant: -10),
            textField.heightAnchor.constraint(equalToConstant: 30),
            
            // Add button constraints
            addButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.widthAnchor.constraint(equalToConstant: 100),
            addButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Scroll view constraints
            scrollView.topAnchor.constraint(equalTo: textField.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func addTodo() {
        let text = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        let newTodo = TodoItem(title: text)
        todos.append(newTodo)
        textField.stringValue = ""
        
        tableView.reloadData()
        
        // Scroll to bottom to show new item
        let lastRow = todos.count - 1
        if lastRow >= 0 {
            tableView.scrollRowToVisible(lastRow)
        }
    }
    
    private func toggleTodo(at index: Int) {
        guard index < todos.count else { return }
        todos[index].isCompleted.toggle()
        tableView.reloadData(forRowIndexes: IndexSet(integer: index), 
                           columnIndexes: IndexSet(integer: 0))
    }
    
    private func deleteTodo(at index: Int) {
        guard index < todos.count else { return }
        todos.remove(at: index)
        tableView.removeRows(at: IndexSet(integer: index), withAnimation: .slideUp)
    }
}

// MARK: - Table View Data Source
extension TodoViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        return todos.count
    }
}

// MARK: - Table View Delegate
extension TodoViewController: NSTableViewDelegate {
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let todo = todos[row]
        
        let cellView = TodoCellView()
        cellView.configure(with: todo, index: row, delegate: self)
        
        return cellView
    }
    
    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        return 40
    }
}

// MARK: - Todo Cell Delegate
protocol TodoCellDelegate: AnyObject {
    func didToggleTodo(at index: Int)
    func didDeleteTodo(at index: Int)
}

extension TodoViewController: TodoCellDelegate {
    func didToggleTodo(at index: Int) {
        toggleTodo(at: index)
    }
    
    func didDeleteTodo(at index: Int) {
        deleteTodo(at: index)
    }
}

// MARK: - Custom Table Cell View
class TodoCellView: NSTableCellView {
    private var checkbox: NSButton!
    private var titleLabel: NSTextField!
    private var deleteButton: NSButton!
    private var currentIndex: Int = 0
    
    weak var delegate: TodoCellDelegate?
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    private func setupCell() {
        // Checkbox
        checkbox = NSButton()
        checkbox.setButtonType(.switch)
        checkbox.title = ""
        checkbox.translatesAutoresizingMaskIntoConstraints = false
        checkbox.target = self
        checkbox.action = #selector(checkboxToggled)
        
        // Title label
        titleLabel = NSTextField()
        titleLabel.isEditable = false
        titleLabel.isBordered = false
        titleLabel.backgroundColor = .clear
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Delete button
        deleteButton = NSButton()
        deleteButton.title = "Delete"
        deleteButton.bezelStyle = .rounded
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.target = self
        deleteButton.action = #selector(deleteButtonClicked)
        
        addSubview(checkbox)
        addSubview(titleLabel)
        addSubview(deleteButton)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            checkbox.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 5),
            checkbox.centerYAnchor.constraint(equalTo: centerYAnchor),
            checkbox.widthAnchor.constraint(equalToConstant: 20),
            
            titleLabel.leadingAnchor.constraint(equalTo: checkbox.trailingAnchor, constant: 10),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: deleteButton.leadingAnchor, constant: -10),
            
            deleteButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -5),
            deleteButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            deleteButton.widthAnchor.constraint(equalToConstant: 60),
            deleteButton.heightAnchor.constraint(equalToConstant: 25)
        ])
    }
    
    func configure(with todo: TodoItem, index: Int, delegate: TodoCellDelegate) {
        self.delegate = delegate
        self.currentIndex = index
        
        titleLabel.stringValue = todo.title
        checkbox.state = todo.isCompleted ? .on : .off
        
        // Style completed items
        if todo.isCompleted {
            titleLabel.textColor = .systemGray
            let attributes: [NSAttributedString.Key: Any] = [
                .strikethroughStyle: NSUnderlineStyle.single.rawValue
            ]
            titleLabel.attributedStringValue = NSAttributedString(
                string: todo.title,
                attributes: attributes
            )
        } else {
            titleLabel.textColor = .labelColor
            titleLabel.attributedStringValue = NSAttributedString(string: todo.title)
        }
    }
    
    @objc private func checkboxToggled() {
        delegate?.didToggleTodo(at: currentIndex)
    }
    
    @objc private func deleteButtonClicked() {
        delegate?.didDeleteTodo(at: currentIndex)
    }
}

// MARK: - Main Entry Point
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()