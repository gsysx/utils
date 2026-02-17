import SwiftUI


/**
 Why .task over .onAppear?

 Automatically cancels when view disappears

 Respects structured concurrency

 Prevents duplicate calls
 
 
 
 Your table view scrolls slowly. What do you fix?
 tableView.rowHeight = UITableView.automaticDimension
 tableView.estimatedRowHeight = 80

 */
