# Synthetic tutorial for the original 42 steps. No respondent rows are read.
# The public frequencies constrain single items and one two-way table only.
make_example <- function() {
  ratings <- read.csv("data/ratings.csv")
  satisfaction <- c("Very dissatisfied","Dissatisfied","Neither satisfied nor dissatisfied","Satisfied","Very satisfied")
  condition <- c("Very poor","Poor","Fair","Good","Very good")
  location <- c("Very inconvenient","Inconvenient","Neither convenient nor inconvenient","Convenient","Very convenient")
  cost <- c("Very unaffordable","Unaffordable","Neither affordable nor unaffordable","Affordable","Very affordable")
  # Rows = affordability, columns = satisfaction. From the project's aggregate table.
  counts <- rbind(c(1,2,3,0,0),c(0,3,3,5,1),c(0,3,8,18,2),
                  c(2,3,11,36,8),c(0,2,1,15,7))
  pairs <- as.data.frame(as.table(counts),stringsAsFactors=FALSE)
  a <- rep(rep(cost,5),pairs$Freq)
  s <- rep(rep(satisfaction,each=5),pairs$Freq)
  set.seed(734)
  id <- sample.int(136)
  draw <- function(item,labels=satisfaction,extra=NA_character_) {
    row <- ratings[ratings$item==item,]
    values <- rep(labels,as.integer(row[1,paste0("score",1:5)]))
    sample(c(values,rep_len(extra,row$unrated)))
  }
  frame <- data.frame(directory_number=1:40,street_address=paste("Example Street",1:40),property_name=sprintf("Example %02d",1:40),
                      building_count=rep(1:5,8))
  set.seed(234)
  selected <- sample.int(40,20)
  students <- data.frame(timestamp=sprintf("Example %03d",1:136),student_status="Yes",
    school="Example school",complex=sample(frame$property_name[selected],136,TRUE),
    building="1",overall=c(s,"Satisfied",NA)[id],
    condition=draw("Physical condition",condition),space=draw("Living space"),
    amenities=draw("Amenities",extra=c("Have not used the amenities",rep("No amenities provided",3))),
    safety=draw("Safety and security"),maintenance=draw("Maintenance response",extra="Have not submitted a maintenance request"),
    location=draw("Location convenience",location),cost=c(a,NA,"Very affordable")[id],
    duration="Example",arrangement="Example")
  others <- students[1:8,]
  others$student_status <- "No"
  others$timestamp <- sprintf("Example %03d",137:144)
  dir.create("demo",showWarnings=FALSE)
  writexl::write_xlsx(list(provo_student_housing=frame),"demo/frame.xlsx")
  write.csv(rbind(students,others),"demo/responses.csv",row.names=FALSE,na="")
}
make_example()
